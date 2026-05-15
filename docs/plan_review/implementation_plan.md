# Implementation Plan: Airline Reservation Frontend WebApp (Demo Mock)

This plan outlines the steps to build the frontend mock application for the Airline Reservation System. The UI will strictly follow the Apple-style design constraints defined in `DESIGN.md`, ensuring a photography-first, high-end presentation without relying on generic component libraries like Ant Design for structural components.

## User Review Required

> [!IMPORTANT]
> Since `DESIGN.md` strictly forbids borders, shadows (except one specific product shadow), and decorative gradients, we will avoid using Ant Design for core structural elements (like Buttons, Cards, and Navigations) because overriding Antd's default CSS is often messier than building clean components from scratch. We will only use Antd for complex functional components (like DatePicker or Select) if absolutely necessary. Do you approve this approach?

## Open Questions

> [!WARNING]
> 1. **Fonts**: `SF Pro Display` and `SF Pro Text` are Apple-specific fonts. On Windows/Linux, do you agree to use `Inter` with adjusted letter-spacing as the fallback, as recommended in `DESIGN.md`?
> 2. **Assets**: The design relies heavily on "edge-to-edge product tiles" and "reverent product photography". Since we are building a mock, do you want me to use placeholder images from Unsplash (e.g., beautiful planes, destinations, clouds) to achieve the Apple-like photography-first aesthetic?

## Proposed Changes

Separate into logical phases.

### 1. Foundation (CSS & Design Tokens)
- [NEW] `frontend/src/index.css`: Translate all YAML tokens from `DESIGN.md` into CSS variables (`--color-primary`, `--font-hero-display`, `--spacing-section`, etc.).
- [NEW] `frontend/src/App.css`: Setup the global reset, base body typography (17px SF Pro Text), and background colors.

### 2. Core Reusable Components
We will build strict, generic UI components mapping directly to `DESIGN.md` components:
- [NEW] `frontend/src/components/ui/ButtonPrimary.tsx` (Action Blue, pill shape)
- [NEW] `frontend/src/components/ui/ButtonDarkUtility.tsx`
- [NEW] `frontend/src/components/ui/GlobalNav.tsx` (True black nav bar)
- [NEW] `frontend/src/components/ui/ProductTile.tsx` (Light and Dark variants)
- [NEW] `frontend/src/components/ui/StoreUtilityCard.tsx` (For grids)
- [NEW] `frontend/src/components/ui/Footer.tsx`

### 3. Mock Data & State Management
- [NEW] `frontend/src/mockData/flights.ts`: Mock JSON data for flights, seat availability, and pricing.
- [NEW] `frontend/src/mockData/bookings.ts`: Mock data for user's past bookings and admin dashboard stats.
- [MODIFY] `frontend/src/store/bookingDraftStore.ts`: Implement actions to select flight, add passengers, and choose add-ons.

### 4. User Role Pages
- [NEW] `frontend/src/pages/user/Home.tsx` (UC01: Search Flights with Hero tile and dark/light alternating sections).
- [NEW] `frontend/src/pages/user/SelectFare.tsx` (UC02: Select fare and fill passenger info).
- [NEW] `frontend/src/pages/user/Checkout.tsx` (UC03 & UC05: Payment processing and promo code application).
- [NEW] `frontend/src/pages/user/ManageBooking.tsx` (UC04, UC06, UC07: Reschedule, Cancel, Check-in).

### 5. Admin Role Pages
- [NEW] `frontend/src/pages/admin/Dashboard.tsx` (UC09: Analytics dashboard using `StoreUtilityCard` grid).
- [NEW] `frontend/src/pages/admin/BookingManagement.tsx` (UC08: View and manual confirm bookings).
- [NEW] `frontend/src/pages/admin/FlightManagement.tsx`: Manage flight schedules and pricing.

### 6. Routing Setup
- [NEW] `frontend/src/routes.tsx`: Configure `react-router-dom` to switch between `/`, `/booking/*`, and `/admin/*`.
- [MODIFY] `frontend/src/App.tsx`: Provide router and TanStack Query client.

## Verification Plan

### Manual Verification
- Start the Vite dev server (`npm run dev`).
- Visually inspect the UI across User and Admin flows.
- Verify typography letter-spacing, button shapes (pill vs utility), and the exact absence of generic shadows/gradients according to `DESIGN.md`.
- Simulate a full booking flow (Search -> Fare -> Checkout) using Zustand mock state.
