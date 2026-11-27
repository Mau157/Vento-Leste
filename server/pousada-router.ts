import { z } from "zod";
import { publicProcedure, router } from "./_core/trpc";
import { createReservation, createRoom, deleteReservation, deleteRoom, listReservations, listRooms, updateReservation, updateRoom } from "./room-reservation-service";

const roomInput = z.object({
  roomNumber: z.string().trim().min(1, "A identificação do quarto é obrigatória."),
  category: z.string().trim().min(1, "A categoria é obrigatória."),
  capacity: z.number().int().min(1, "A capacidade deve ser maior que zero."),
  amenities: z.string().default(""),
});
const reservationInput = z.object({
  roomId: z.number().int().positive("Selecione um quarto."),
  guestName: z.string().trim().min(1, "O nome do hóspede é obrigatório."),
  guestPhone: z.string().default(""),
  guests: z.number().int().min(1, "Informe ao menos um hóspede."),
  checkIn: z.string().min(1, "A data de entrada é obrigatória."),
  checkOut: z.string().min(1, "A data de saída é obrigatória."),
  notes: z.string().default(""),
});
const idInput = z.object({ id: z.number().int().positive() });

export const pousadaRouter = router({
  rooms: router({
    list: publicProcedure.query(() => listRooms()),
    create: publicProcedure.input(roomInput).mutation(({ input }) => createRoom(input)),
    update: publicProcedure.input(idInput.extend(roomInput.shape)).mutation(({ input }) => {
      const { id, ...value } = input;
      return updateRoom(id, value);
    }),
    delete: publicProcedure.input(idInput).mutation(({ input }) => deleteRoom(input.id)),
  }),
  reservations: router({
    list: publicProcedure.input(z.object({ roomId: z.number().int().positive().optional() }).optional()).query(({ input }) => listReservations(input?.roomId)),
    create: publicProcedure.input(reservationInput).mutation(({ input }) => createReservation(input)),
    update: publicProcedure.input(idInput.extend(reservationInput.shape)).mutation(({ input }) => {
      const { id, ...value } = input;
      return updateReservation(id, value);
    }),
    delete: publicProcedure.input(idInput).mutation(({ input }) => deleteReservation(input.id)),
  }),
});
