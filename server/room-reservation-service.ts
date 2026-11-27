import { TRPCError } from "@trpc/server";
import {
  countRooms, findDuplicateRoom, findReservation, findRoom,
  insertReservation, insertRoom, listReservations, listRooms, removeReservationRecord,
  removeRoomRecord, roomHasReservations, updateReservationRecord, updateRoomRecord,
} from "./pousada-repository";
import type { ReservationAvailabilityCheck } from "./pousada-repository";

export type RoomInput = { roomNumber: string; category: string; capacity: number; amenities: string };
export type ReservationInput = { roomId: number; guestName: string; guestPhone: string; guests: number; checkIn: string; checkOut: string; notes: string };

function requireText(value: string, label: string) {
  const normalized = value.trim();
  if (!normalized) throw new TRPCError({ code: "BAD_REQUEST", message: `${label} é obrigatório.` });
  return normalized;
}

function validateRoom(input: RoomInput) {
  const roomNumber = requireText(input.roomNumber, "A identificação do quarto");
  const category = requireText(input.category, "A categoria");
  if (!Number.isInteger(input.capacity) || input.capacity < 1) throw new TRPCError({ code: "BAD_REQUEST", message: "A capacidade deve ser um número inteiro maior que zero." });
  return { ...input, roomNumber, category, amenities: input.amenities.trim() };
}

function parseDate(value: string, label: string) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) throw new TRPCError({ code: "BAD_REQUEST", message: `${label} é obrigatória e deve ser uma data válida.` });
  const date = new Date(`${value}T00:00:00.000Z`);
  if (Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== value) throw new TRPCError({ code: "BAD_REQUEST", message: `${label} não é uma data válida.` });
  return value;
}

function normalizeReservation(input: ReservationInput) {
  const guestName = requireText(input.guestName, "O nome do hóspede");
  const checkIn = parseDate(input.checkIn, "A data de entrada");
  const checkOut = parseDate(input.checkOut, "A data de saída");
  if (checkOut <= checkIn) throw new TRPCError({ code: "BAD_REQUEST", message: "A data de saída deve ser posterior à data de entrada." });
  if (!Number.isInteger(input.guests) || input.guests < 1) throw new TRPCError({ code: "BAD_REQUEST", message: "O número de hóspedes deve ser um inteiro maior que zero." });
  return { ...input, guestName, checkIn, checkOut, guestPhone: input.guestPhone.trim(), notes: input.notes.trim() };
}

function checkAvailability(input: ReservationInput): ReservationAvailabilityCheck {
  return (room, hasConflict) => {
    if (!room) throw new TRPCError({ code: "NOT_FOUND", message: "O quarto selecionado não foi encontrado." });
    if (input.guests > room.capacity) throw new TRPCError({ code: "BAD_REQUEST", message: `Este quarto comporta até ${room.capacity} hóspede(s).` });
    if (hasConflict) throw new TRPCError({ code: "CONFLICT", message: "Este quarto já possui uma reserva que se sobrepõe a esse período." });
  };
}

export { listRooms, listReservations };

export async function createRoom(input: RoomInput) {
  const value = validateRoom(input);
  const totalRooms = await countRooms();
  if (totalRooms >= 8) throw new TRPCError({ code: "CONFLICT", message: "A pousada tem oito quartos cadastrados. Não é possível adicionar outro." });
  const duplicate = await findDuplicateRoom(value.roomNumber);
  if (duplicate) throw new TRPCError({ code: "CONFLICT", message: "Já existe um quarto com essa identificação." });
  const id = await insertRoom(value);
  return { id, ...value };
}

export async function updateRoom(id: number, input: RoomInput) {
  const value = validateRoom(input);
  if (!await findRoom(id)) throw new TRPCError({ code: "NOT_FOUND", message: "Quarto não encontrado." });
  if (await findDuplicateRoom(value.roomNumber, id)) throw new TRPCError({ code: "CONFLICT", message: "Já existe um quarto com essa identificação." });
  await updateRoomRecord(id, value);
  return findRoom(id);
}

export async function deleteRoom(id: number) {
  if (!await findRoom(id)) throw new TRPCError({ code: "NOT_FOUND", message: "Quarto não encontrado." });
  if (await roomHasReservations(id)) throw new TRPCError({ code: "CONFLICT", message: "Não é possível excluir este quarto enquanto houver reservas vinculadas." });
  await removeRoomRecord(id);
  return { success: true as const };
}

export async function createReservation(input: ReservationInput) {
  const value = normalizeReservation(input);
  const id = await insertReservation(value, checkAvailability(value));
  return { id, ...value };
}

export async function updateReservation(id: number, input: ReservationInput) {
  const value = normalizeReservation(input);
  const updated = await updateReservationRecord(id, value, checkAvailability(value));
  if (!updated) throw new TRPCError({ code: "NOT_FOUND", message: "Reserva não encontrada." });
  return findReservation(id);
}

export async function deleteReservation(id: number) {
  if (!await findReservation(id)) throw new TRPCError({ code: "NOT_FOUND", message: "Reserva não encontrada." });
  await removeReservationRecord(id);
  return { success: true as const };
}
