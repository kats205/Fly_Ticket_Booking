# Discovery Report: Airline Reservation Frontend WebApp (Demo Mock)

**Date**: 2026-05-15

## Architecture & Requirements Snapshot

### Objective
Design and implement a mock demo frontend for the Airline Reservation System based on existing business logic and strictly adhering to the `DESIGN.md` (Apple-style design system).

### Roles
1. **User (Khách hàng)**: Tìm kiếm, Đặt vé, Thanh toán, Quản lý Booking, Đổi/Hủy vé, Check-in.
2. **Admin (Quản trị viên)**: Dashboard báo cáo, Quản lý chuyến bay, Quản lý Booking, Quản lý Khuyến mãi, Quản lý Người dùng.
*(Note: Staff/Employee role is removed as requested).*

### Key Workflows (From Business Logic)
#### User Facing
- **UC01**: Search Flights (One-way/Round-trip, passenger count, seat class, ±3 days grid).
- **UC02**: Select Fare & Passenger Info (Select class, fill info, add-ons: baggage, meal).
- **UC03 & UC05**: Payment & Promotion (Apply promo code, choose payment gateway).
- **UC04 & UC06 & UC07**: Manage Bookings (Reschedule flight, cancel/refund, online check-in & seat selection).

#### Admin Facing
- **UC08**: Booking Management (Search, view details, manual confirm, cancel).
- **UC09**: Analytics Dashboard (Revenue, top routes, flight performance).
- **Flight & Promo Management**: Create/Edit flights, generate promo codes.

### Design System Constraints (`DESIGN.md`)
- **Philosophy**: Photography-first, edge-to-edge tiles, UI chrome recedes.
- **Colors**:
  - `primary` (#0066cc) for ALL interactive elements.
  - `canvas` (#ffffff), `canvas-parchment` (#f5f5f7), `surface-tile-1` (#272729).
  - No decorative gradients. Exactly ONE shadow style for product imagery resting on a surface.
- **Typography**: 
  - Display: `SF Pro Display` (negative letter-spacing `-0.28px` to `-0.374px`).
  - Body: `SF Pro Text` at 17px (not 16px).
- **Components**:
  - `global-nav` (true black, 44px).
  - `button-primary` (Action blue, full pill radius).
  - `store-utility-card` for grids (18px radius, white, thin hairline border).

## Existing Patterns & Tech Stack
- **Framework**: React + Vite + TypeScript.
- **State Management**: Zustand (`authStore`, `bookingDraftStore`).
- **Data Fetching**: `@tanstack/react-query` + Axios.
- **Styling**: Vanilla CSS (CSS Variables mapped to DESIGN.md tokens).

## Technical Constraints
- The UI is currently a "demo mock", meaning frontend routing, state management, and mock API responses will be used to simulate the backend.
- Strictly map CSS variables to the values defined in `DESIGN.md`.
