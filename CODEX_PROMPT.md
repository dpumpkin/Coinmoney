# Coinmoney Flutter App - Codex Implementation Prompt

## Project Overview
Coinmoney is a Flutter-based cryptocurrency trading app with 5 main tabs: Home, Trade, Market, Favorites, Wallet. The app uses a central `AppState` (ChangeNotifier) for state management with mock data in `CoinMockData`.

**Tech Stack:** Flutter 3.x, Dart, Material Design 3, no external state management packages.

---

## Requirements (5 Tasks)

### 1. Currency Selection in Exchange Flow
**Location:** `lib/screens/operations/crypto_operation_screen.dart` (Exchange tab, `_tabIndex == 2`)

**Current State:** Hardcoded `_fromSymbol = 'BTC'`, `_toSymbol = 'ETH'` with no UI to change them.

**Required:**
- Add a **currency picker modal** when user taps the "From" or "To" coin badge/row in Exchange tab
- Show all available coins from `state.allCoins` (filter out USDT for "From" if needed)
- Include search/filter in the picker
- Update `_fromSymbol` / `_toSymbol` and recalculate receive quantity
- Persist selection during the flow

---

### 2. Implement Spot / Margin / Grid / Fiat Screens
**Location:** `lib/screens/trade/trade_spot_screen.dart` (lines 18, 142-188)

**Current State:** Four tabs exist in UI (`_modes = ['Spot', 'Margin', 'Grid', 'Fiat']`) but only **Spot** has implementation. Other tabs show the same Spot UI.

**Required:**
Create **3 new screen files** (or extend existing with proper separation):
- `lib/screens/trade/trade_margin_screen.dart` — Margin trading with leverage selector, isolated/cross margin, liquidation price display
- `lib/screens/trade/trade_grid_screen.dart` — Grid trading bot config: price range (upper/lower), grid count, investment amount, profit per grid
- `lib/screens/trade/trade_fiat_screen.dart` — Fiat on-ramp: payment method selector, amount, KYC status check, provider list (MoonPay, Banxa, etc.)

**Navigation:** Update `TradeSpotScreen` to navigate to these screens when tabs change, OR convert to a `PageView` with 4 distinct pages. Keep the shared order book / chart area if applicable.

---

### 3. Camera Integration for KYC/Verification
**Location:** `lib/screens/auth/registration_flow_screen.dart` (steps 5-7: `_buildScanIntroStep`, `_buildCameraCaptureStep`, `_buildSelfieStep`)

**Current State:** Steps 6 (document capture) and 7 (selfie) are **static placeholder UIs** — no actual camera access.

**Required:**
- Add `camera` package to `pubspec.yaml`
- Implement **real camera preview** in `_buildCameraCaptureStep` (step 6) for document scanning:
  - Full-screen camera preview with overlay frame (passport/ID card outline)
  - Auto-capture when edges detected (or manual shutter button)
  - Save captured image to temporary file / state
- Implement **selfie camera** in `_buildSelfieStep` (step 7):
  - Front-facing camera preview with face oval overlay
  - Capture and validate face is in frame
- Add permission handling (camera permission request via `permission_handler`)
- Show captured preview before "Continue" with retake option
- **Fallback:** If camera unavailable (emulator/web), keep current placeholder but show "Camera not available" notice

**Dependencies to add:**
```yaml
camera: ^0.10.5+9
permission_handler: ^11.3.0
```

---

### 4. Add Kazakhstan to Registration Country Dropdown
**Location:** `lib/screens/auth/registration_flow_screen.dart` (lines 566-571, `_buildSubmitDocsStep`)

**Current State:** Dropdown only has: Ukraine, Poland, United States

**Required:**
- Add **Kazakhstan** to the country list
- Add Kazakhstan flag asset (or use emoji 🇰🇿 / circular flag widget)
- Ensure the `UkraineFlagCircle` widget (used in selected item builder) supports Kazakhstan or create a generic `CountryFlagCircle` widget
- Update the dropdown items and selected item builder accordingly

---

### 5. Fix "My Assets" Search & Favorites Functionality
**Location A (Search):** `lib/screens/wallet/wallet_screen.dart` — Portfolio tab (`_buildPortfolioTab`, lines 311-502)

**Current State:** Search icon exists in header (line 394) but **no search field or filtering logic**.

**Required:**
- Add expandable search field in the "My Assets" header (tap search icon → expands TextField)
- Filter `assets` list by coin symbol/name as user types
- Show "No results" when empty
- Clear search on collapse

**Location B (Favorites):** `lib/screens/market/market_screen.dart` (lines 318-329, `onAddFavorite`)

**Current State:** `state.toggleFavorite(coin.symbol)` is called but **only updates in-memory list** — no persistence, and the SnackBar shows but the heart icon in `CoinPairCard` may not update visually immediately.

**Required:**
- Ensure `CoinPairCard` (in `lib/widgets/coin_pair_card.dart`) reacts to favorite changes via `AppState` listener
- Verify `AppState.isFavorite()` is used correctly in the card
- Add visual feedback: animate heart icon fill/empty on tap
- Optional: Persist favorites to `shared_preferences` for app restart survival

---

## Key Files to Modify

| Task | Primary Files | Supporting Files |
|------|---------------|------------------|
| 1 | `crypto_operation_screen.dart` | `coin_model.dart`, `app_state.dart` |
| 2 | `trade_spot_screen.dart` + **3 new files** | `main_shell.dart` (navigation) |
| 3 | `registration_flow_screen.dart` | `pubspec.yaml`, new camera service |
| 4 | `registration_flow_screen.dart` | `app_illustrations.dart` (flag widget) |
| 5A | `wallet_screen.dart` | `app_state.dart` |
| 5B | `market_screen.dart`, `coin_pair_card.dart` | `app_state.dart` |

---

## Implementation Notes

### State Management Pattern
- All state lives in `AppState` (`lib/state/app_state.dart`)
- Access via `AppStateScope.of(context)`
- Call `notifyListeners()` after mutations
- UI rebuilds via `AnimatedBuilder` in `main.dart`

### Navigation
- Named routes in `main.dart` (`/home`, `/trade`, etc.)
- Push new screens via `Navigator.push(MaterialPageRoute(...))`
- Bottom tabs managed by `MainShellScreen` + `AppState.setBottomTab()`

### Theming
- Colors via `AppColors.of(context)` (light/dark aware)
- Card decoration: `c.cardDecoration(radius: 12)`
- Primary blue: `AppColors.primaryBlue`
- Positive green: `AppColors.positiveTextGreen`
- Negative red: `AppColors.negativeTextRed`

### Mock Data
- Coins: `CoinMockData.coins` (15 coins)
- Use `state.allCoins` for full list, `state.findCoin(symbol)` for lookup
- Holdings/portfolio: `state.portfolioCoins` (coins with `holdings > 0`)

---

## Acceptance Criteria

| Task | Verify By |
|------|-----------|
| 1 | Exchange tab → tap From/To → picker opens → select coin → amounts recalc |
| 2 | Trade screen → tap Margin/Grid/Fiat tabs → distinct UIs load (not Spot clone) |
| 3 | Registration → step 6/7 → camera preview works → capture → preview shows |
| 4 | Registration → step 4 → Kazakhstan in dropdown → flag shows |
| 5A | Wallet → Portfolio → tap search → filter works → clear works |
| 5B | Market → tap star on any coin → heart fills → appears in Favorites tab |

---

## Suggested Implementation Order

1. **Task 4** (Kazakhstan) — Quick win, isolated change
2. **Task 5A** (My Assets search) — Self-contained in Wallet screen
3. **Task 5B** (Favorites sync) — Verify `CoinPairCard` + `AppState` wiring
4. **Task 1** (Exchange currency picker) — New modal component, reusable
5. **Task 3** (Camera KYC) — Needs permissions, platform config, testing on device
6. **Task 2** (Margin/Grid/Fiat screens) — Largest effort, 3 new screens

---

## Testing Checklist
- [ ] Run `flutter pub get` after adding camera/permission_handler
- [ ] iOS: Add `NSCameraUsageDescription` to `ios/Runner/Info.plist`
- [ ] Android: Camera permission auto-added by plugin
- [ ] Test on physical device (camera won't work on most emulators)
- [ ] Verify dark/light theme consistency on new screens
- [ ] Check bottom nav state preserved when pushing new routes

---

## Deliverables
- Modified existing files per above
- 3 new screen files for Task 2
- Updated `pubspec.yaml` with camera dependencies
- Kazakhstan flag asset (if not using emoji)
- Brief README note on camera permission setup for iOS/Android