import { create } from 'zustand';

interface BookingDraftState {
  selectedFlightId: string | null;
  passengerCount: number;
  setFlight: (id: string) => void;
  clearDraft: () => void;
  // Add other states as needed
}

export const useBookingDraftStore = create<BookingDraftState>((set) => ({
  selectedFlightId: null,
  passengerCount: 1,
  setFlight: (id) => set({ selectedFlightId: id }),
  clearDraft: () => set({ selectedFlightId: null, passengerCount: 1 }),
}));
