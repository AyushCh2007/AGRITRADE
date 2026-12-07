# AgriTrade UI/UX Design System Notes

Derived from reference designs in `frontend-reference/` for the AgriTrade farmer-to-buyer grain marketplace.

---

## 1. Design Philosophy & Aesthetic
- **Domain:** High-trust Agricultural Commodity Exchange & Academic DBMS Interface.
- **Visual Style:** Clean, modern fintech/trading portal aesthetic with agricultural branding.
- **Tone:** Professional, reliable, data-dense, accessible, and structured with clear relational hierarchy.

---

## 2. Design Tokens & Specifications

### Color Palette
- **Primary / Brand Greens:**
  - Dark Forest Green (`--color-primary-dark`): `#14532D` (headings, high-emphasis text, brand badge)
  - Agri Green (`--color-primary`): `#16A34A` / `#1E7E34` (primary buttons, active tabs, success states)
  - Medium Emerald (`--color-primary-hover`): `#15803D`
  - Sage / Mint Background Tint (`--color-bg-page`): `#F4F8F4` (soft tinted page background)
  - Light Accent Green (`--color-primary-light`): `#E8F5E9` / `#DCFCE7` (hero backgrounds, highlight cards)
- **Harvest & Warning Accents (Gold/Amber):**
  - Amber Gold (`--color-accent`): `#D97706` / `#F59E0B` (harvest season chips, badges)
  - Amber Light (`--color-accent-light`): `#FEF3C7` (pending statuses, quality highlights)
  - Amber Dark (`--color-accent-dark`): `#92400E`
- **Functional Status Colors:**
  - Success / Active / Confirmed / Delivered: Text `#15803D`, BG `#DCFCE7`, Border `#86EFAC`
  - Pending / In-Transit / Dispatched: Text `#B45309`, BG `#FEF3C7`, Border `#FDE68A`
  - Danger / Cancelled / Anomaly / Error: Text `#B91C1C`, BG `#FEE2E2`, Border `#FCA5A5`
  - Neutral / Inactive / Sold Out: Text `#475569`, BG `#F1F5F9`, Border `#CBD5E1`
  - Info / Dispatched: Text `#1D4ED8`, BG `#DBEAFE`, Border `#93C5FD`
- **Surfaces & Borders:**
  - Surface White (`--color-surface`): `#FFFFFF`
  - Surface Muted (`--color-surface-subtle`): `#F8FAFC`
  - Border Light (`--color-border`): `#E2E8F0`
  - Border Green (`--color-border-green`): `#D1E7DD`
- **Typography Colors:**
  - Text Primary (`--color-text-main`): `#0F172A`
  - Text Secondary (`--color-text-muted`): `#475569`
  - Text Light (`--color-text-light`): `#94A3B8`
  - Text Inverted (`--color-text-inverted`): `#FFFFFF`

### Typography Scale
- **Font Stack:** System native stack: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif, "Apple Color Emoji", "Segoe UI Emoji"`
- **Heading Scales:**
  - `h1` (Hero / Main Page Title): `1.875rem` - `2.25rem` (30px - 36px), font-weight: `700`, line-height: `1.2`, letter-spacing: `-0.02em`
  - `h2` (Section Titles): `1.375rem` - `1.5rem` (22px - 24px), font-weight: `700`, letter-spacing: `-0.01em`
  - `h3` (Card / Modal Headings): `1.125rem` - `1.25rem` (18px - 20px), font-weight: `600`
  - `h4` (Subsection / Fieldset Labels): `0.9375rem` - `1rem` (15px - 16px), font-weight: `600`
- **Body & Captions:**
  - Body Regular: `0.875rem` (14px), line-height: `1.55`
  - Body Small / Metadata: `0.8125rem` (13px), line-height: `1.4`
  - Micro / Badges / Pills: `0.6875rem` - `0.75rem` (11px - 12px), font-weight: `600`, letter-spacing: `0.02em`
  - Metrics / Numbers: Tabular figures, bold weights (`700`), `1.25rem` - `1.5rem`

### Spacing Scale
- Compact, information-dense layout suitable for trading and admin views:
  - `--space-2xs`: `0.25rem` (4px)
  - `--space-xs`: `0.5rem` (8px)
  - `--space-sm`: `0.75rem` (12px)
  - `--space-md`: `1rem` (16px)
  - `--space-lg`: `1.5rem` (24px)
  - `--space-xl`: `2rem` (32px)
  - `--space-2xl`: `3rem` (48px)
- Max Container Width: `1360px` with responsive gutters `1rem` to `1.5rem`.

### Border Radius
- Full Pills (`--radius-pill`): `9999px` (status badges, category tags, user role pill)
- Small (`--radius-sm`): `4px` - `6px` (inputs, select dropdowns, icon buttons)
- Regular (`--radius-md`): `8px` - `10px` (buttons, small cards, table containers)
- Large (`--radius-lg`): `12px` - `14px` (main cards, hero panels, order fulfillment containers)

### Shadows
- Subtle elevation preserving clean border definition:
  - `--shadow-sm`: `0 1px 2px 0 rgba(0, 0, 0, 0.05)`
  - `--shadow-md`: `0 4px 6px -1px rgba(0, 0, 0, 0.07), 0 2px 4px -2px rgba(0, 0, 0, 0.04)`
  - `--shadow-lg`: `0 10px 15px -3px rgba(0, 0, 0, 0.08), 0 4px 6px -4px rgba(0, 0, 0, 0.04)`
  - Card Hover Elevation: `0 8px 16px -2px rgba(22, 101, 52, 0.12), 0 3px 6px -2px rgba(0, 0, 0, 0.04)`

---

## 3. Component Styles

### Navbar & Header Layout
- **Sticky Top Bar:** Tinted background (`#F4F8F4`), border-bottom `1px solid #DCECE0`.
- **Left Brand Section:** Green sprout/leaf SVG icon + bold "AgriTrade" logo text in brand green.
- **Nav Links:** Tab pills with active indicator (`#16A34A` background with white text when active, hover background `#E8F5E9`).
- **Right Utility Area:** Search bar with magnifying glass icon, Role Pill (`Role: Farmer / Buyer / Admin (Simulated)`), notification bell, user name and Logout link.
- **Mobile Menu Toggle:** Hamburger button (vanilla JS toggle) for responsive viewport < 768px.
- **Mandi Spot Ticker (Sub-bar):** Subtle marquee/ticker bar directly under navbar showing live fictional spot prices (Wheat, Paddy, Maize, Mustard) and transaction isolation guarantee.

### Hero Section
- Pale green gradient background (`#E8F5E9` to `#F4F8F4`), rounded corners (`14px`), subtle border (`#D1E7DD`).
- Includes headline, descriptive text, batch tag pill, and integrated KPI counters (Active Listings, Avg Wheat Price, Verified Producers).
- Right-side quality reassurance card ("FSSAI & AGMARK Rigor", inspection pass rates).

### Buttons
- **Primary (`.btn-primary`):** Solid green `#16A34A`, white text, hover `#15803D`, font-weight `600`, padding `0.5rem 1rem`.
- **Secondary (`.btn-secondary`):** White background, border `#D1D5DB`, text `#374151`, hover `#F3F4F6`.
- **Outline (`.btn-outline`):** White background, green border `#16A34A`, green text `#16A34A`, hover `#F0FDF4`.
- **Danger (`.btn-danger`):** Red background `#EF4444`, white text, hover `#DC2626`.
- **Ghost (`.btn-ghost`):** Transparent background, text `#475569`, hover `#E2E8F0`.

### Cards & Listing Items
- White background (`#FFFFFF`), border `1px solid #E2E8F0`, border-radius `10px`, overflow hidden.
- Listing card format:
  - Top image area with aspect ratio 16:10, fallback CSS/SVG grain pattern when image is missing.
  - Floating badges for grade (e.g. `Grade A+`) and season (`Rabi 2026`).
  - Title & variety, district location with pin icon.
  - Available stock progress bar (`Available: X Qtl / Y Qtl Harvested`).
  - Quality specification chips (Moisture %, Purity %, Grade).
  - Price per quintal prominently formatted with "Quick Order" / "View Listing" button.

### Tables
- Contained within rounded, bordered boxes with horizontal scroll support (`overflow-x: auto`).
- Headers: Light slate background (`#F8FAFC`), uppercase muted text (`0.75rem`), font-weight `600`.
- Cells: Vertical alignment center, padding `0.75rem 1rem`, border-bottom `1px solid #F1F5F9`.
- Interactive hover highlight on rows (`#F0FDF4`).
- Embedded dual-tone progress bars for stock/sold percentages.

### Forms & Input Controls
- Clear labels with optional/required indicators.
- Text inputs, numbers, selects: `1px solid #CBD5E1`, border-radius `6px`, padding `0.5rem 0.75rem`.
- Focus state: Green border `#16A34A` and soft focus ring (`box-shadow: 0 0 0 3px rgba(22, 163, 74, 0.15)`).
- Radio / Card selectors: Form options styled as selectable interactive cards with green borders upon selection (e.g. Role selector in registration).

### Status Badges & Pills
- Small rounded chips (`border-radius: 9999px`), padding `0.2rem 0.65rem`.
- Specific role & status palettes:
  - `active` / `confirmed` / `delivered` / `paid`: Green pill
  - `pending` / `in_transit` / `dispatched`: Amber/Yellow pill
  - `sold_out` / `inactive` / `not_dispatched`: Gray pill
  - `cancelled` / `failed`: Red pill

### Flash Messages
- Positioned prominently below navbar with color-coded left borders and background tints (success green, error red, warning amber, info blue).
- Includes close "×" button and auto-dismiss fadeout via vanilla JavaScript.

### Footer Layout
- Clean 4-column footer on light sage green background (`#EAF4EC`), border-top `1px solid #DCECE0`.
- Includes AgriTrade mission description, DBMS Architecture tech tags (MySQL 8.0, ACID, 3NF), Marketplace portal navigation links, and mandatory academic disclaimer:
  *"All data is fictional and illustrative. Commodity transactions and payments are simulated for academic DBMS demonstration."*

---

## 4. Notable Interactions & Animations
- Smooth hover elevation on cards (`translateY(-2px)` and shadow transition).
- Tabbed filters for order fulfillment stages.
- Client-side live total price calculation on listing detail order form (Vanilla JS display-only estimate).
- Client-side image upload preview before submitting farm/listing images.
- Vanilla JS `[data-confirm]` modal/dialog handler for critical actions (delete farm, cancel order).
- Responsive mobile drawer/toggle for navigation.
