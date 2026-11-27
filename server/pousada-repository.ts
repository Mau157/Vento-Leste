import { TRPCError } from "@trpc/server";
import { and, asc, count, eq, gt, lt, ne } from "drizzle-orm";
import { getDb } from "./db";
import { reservations, rooms } from "../drizzle/schema";

async function requireDatabase() {
  const db = await getDb();
  if (!db) throw new TRPCError({ code: "INTERNAL_SERVER_ERROR", message: "O banco de dados está indisponível. Tente novamente." });
  return db;
}

export type ReservationAvailabilityCheck = (room: typeof rooms.$inferSelect | undefined, hasConflict: boolean) => void;

export async function listRooms() {
  const db = await requireDatabase();
  return db.select().from(rooms).orderBy(asc(rooms.roomNumber));
}

export async function listReservations(roomId?: number) {
  const db = await requireDatabase();
  if (roomId) return db.select().from(reservations).where(eq(reservations.roomId, roomId)).orderBy(asc(reservations.checkIn));
  return db.select().from(reservations).orderBy(asc(reservations.checkIn));
}

export async function countRooms() {
  const db = await requireDatabase();
  const [result] = await db.select({ total: count() }).from(rooms);
  return result.total;
}

export async function findRoom(id: number) {
  const db = await requireDatabase();
  const [room] = await db.select().from(rooms).where(eq(rooms.id, id)).limit(1);
  return room;
}

export async function findDuplicateRoom(roomNumber: string, exceptId?: number) {
  const db = await requireDatabase();
  const conditions = [eq(rooms.roomNumber, roomNumber)];
  if (exceptId !== undefined) conditions.push(ne(rooms.id, exceptId));
  const [room] = await db.select({ id: rooms.id }).from(rooms).where(and(...conditions)).limit(1);
  return room;
}

export async function findReservation(id: number) {
  const db = await requireDatabase();
  const [reservation] = await db.select().from(reservations).where(eq(reservations.id, id)).limit(1);
  return reservation;
}

export async function roomHasReservations(roomId: number) {
  const db = await requireDatabase();
  const [reservation] = await db.select({ id: reservations.id }).from(reservations).where(eq(reservations.roomId, roomId)).limit(1);
  return Boolean(reservation);
}

export async function insertRoom(value: typeof rooms.$inferInsert) {
  const db = await requireDatabase();
  const result = await db.insert(rooms).values(value);
  return Number(result[0].insertId);
}

export async function updateRoomRecord(id: number, value: Partial<typeof rooms.$inferInsert>) {
  const db = await requireDatabase();
  await db.update(rooms).set(value).where(eq(rooms.id, id));
}

export async function removeRoomRecord(id: number) {
  const db = await requireDatabase();
  await db.delete(rooms).where(eq(rooms.id, id));
}

export async function insertReservation(value: typeof reservations.$inferInsert, assertAvailable: ReservationAvailabilityCheck) {
  const db = await requireDatabase();
  return db.transaction(async tx => {
    const [room] = await tx.select().from(rooms).where(eq(rooms.id, value.roomId)).for("update");
    const [conflict] = await tx.select({ id: reservations.id }).from(reservations).where(and(
      eq(reservations.roomId, value.roomId),
      lt(reservations.checkIn, value.checkOut),
      gt(reservations.checkOut, value.checkIn),
    )).limit(1);
    assertAvailable(room, Boolean(conflict));
    const result = await tx.insert(reservations).values(value);
    return Number(result[0].insertId);
  });
}

export async function updateReservationRecord(id: number, value: typeof reservations.$inferInsert, assertAvailable: ReservationAvailabilityCheck) {
  const db = await requireDatabase();
  return db.transaction(async tx => {
    const [existing] = await tx.select({ id: reservations.id }).from(reservations).where(eq(reservations.id, id)).for("update");
    if (!existing) return false;
    const [room] = await tx.select().from(rooms).where(eq(rooms.id, value.roomId)).for("update");
    const [conflict] = await tx.select({ id: reservations.id }).from(reservations).where(and(
      eq(reservations.roomId, value.roomId),
      lt(reservations.checkIn, value.checkOut),
      gt(reservations.checkOut, value.checkIn),
      ne(reservations.id, id),
    )).limit(1);
    assertAvailable(room, Boolean(conflict));
    await tx.update(reservations).set(value).where(eq(reservations.id, id));
    return true;
  });
}

export async function removeReservationRecord(id: number) {
  const db = await requireDatabase();
  await db.delete(reservations).where(eq(reservations.id, id));
}
