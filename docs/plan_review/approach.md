# Approach: Airline Reservation Frontend WebApp (Demo Mock)

## Gap Analysis

| Component | Have | Need | Gap |
|-----------|------|------|-----|
| CSS Framework | Vanilla CSS (empty) | Complete design tokens mapping | High - Need to translate `DESIGN.md` into CSS variables exactly. |
| UI Components | Antd | Custom Apple-style components | High - Antd default styling completely violates the design. We must override Antd heavily or build custom components to match the exact specs (SF Pro, pill buttons, tight spacing). |
| User Flow | Nothing | Search → Select → Pay → Manage | Medium - Need to build the mock React pages and link them with React Router. |
| Admin Flow | Nothing | Dashboard → Booking/Flight Mgt | Medium - Standard table/card views but wrapped in the Apple utility card aesthetic. |
| State | Zustand basic setup | Complete mock state logic | Medium - Implement stores with mock data for flights, bookings, etc. |

## Recommended Approach

Given the extreme specificity of `DESIGN.md` (no gradients, one shadow, specific typography and radiuses), relying purely on Ant Design will be problematic because overriding Antd to look exactly like Apple's website is often harder than building from scratch. 

**Approach: "CSS Variables + Custom Minimal Components + Headless UI where possible"**
1. **Foundation**: Build `index.css` with all exact tokens from `DESIGN.md` (colors, typography, spacing, rounded, elevation).
2. **Components**: Build strict, reusable React components (`ButtonPrimary`, `StoreUtilityCard`, `GlobalNav`, `ProductTileLight`, etc.) that map exactly to the YAML components in the design spec.
3. **Mock Data**: Create `mockData.ts` to simulate flights, pricing, and bookings.
4. **Pages**: Assemble the pages using the custom components. 

### Alternative Approaches

1. **Override Antd completely** - Tradeoff: Antd has a lot of structural CSS that is hard to reset. It might leak shadows or borders that violate the strict `DESIGN.md` rules. We will only use Antd for complex things like DatePicker, but style the rest natively.

## Risk Map

| Component | Risk | Reason | Verification |
|-----------|------|--------|-------------|
| Typography (SF Pro) | MEDIUM | Fonts might not render identically on Windows vs Mac | Use Inter as the recommended fallback in `DESIGN.md` with adjusted letter-spacing. |
| Antd overrides | HIGH | Antd defaults might break the clean "museum" aesthetic | Spike a component (e.g., input/button) to ensure we can strip it down. |
| Mock State | LOW | Zustand is already set up | Proceed with normal React development. |
