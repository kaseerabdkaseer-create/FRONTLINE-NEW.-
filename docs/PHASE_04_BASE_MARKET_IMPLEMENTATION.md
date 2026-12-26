# FRONTLINE 1.21.0 — Phase 04: Base Editing & Resource Exchange

## Scope

Phase 04 adds two offline, single-player systems to the existing Godot 4.8 RTS: a safe base-layout editor and an in-game Credits exchange for Alloy and Energy. Credits are fictional game currency. There are no real-money purchases, external payment services, online market APIs or cloud dependencies.

## Base layout editor

- Select a completed friendly facility (the Command Hub is fixed and cannot be moved).
- Choose **Edit Layout** in the contextual command header.
- Tap a destination on the field. The facility follows a 4-unit placement grid and a footprint preview indicates whether the destination is valid.
- Validity checks map bounds, spacing against other facilities, connection to the friendly base network, and the original resource deposit for an Extractor.
- Rotate in 90-degree increments. Confirm commits the new position and rotation; Cancel or Escape restores the exact original transform.
- Confirmed layout changes rebuild navigation and are saved locally. Unconfirmed previews are rolled back before any save.

## Credits and market

- Introduces a separate Credits wallet, initialized to 1,000 per standard operation. Training mode disables trading.
- Alloy and Energy remain the operating/building resources. Credits are only a way to exchange with the local in-game market.
- The exchange uses a visible 50–500 unit quantity selector, 50-unit steps, separate Buy/Sell controls for Alloy and Energy, current stock, per-100-unit quotes, and a last-trade summary.
- Prices are supply-aware: the exchange stock changes the next quote within a bounded range. Buying is rejected without enough Credits, market stock or free warehouse capacity. Selling is rejected without enough owned resources or market capacity.
- Every successful operation changes both the wallet and the relevant resource/market stock atomically, then records a transaction in a local 12-entry ledger.
- The market is an offline game system; values are not real currency.

## Save compatibility

- Save schema increments from version 11 to 12.
- Older saves are still accepted. Saves without Credits receive a 1,000-Credit migration balance and retain default market stock.
- Version 12 saves persist Credits, market stock, the recent market ledger and each facility's rotation. Building positions continue to persist as before.

## Automated acceptance

The Godot regression suite verifies:
- the Market board and Credits HUD are present;
- market quotes are positive and purchases/sales update exact balances;
- insufficient Credits, full storage, unknown resource types and invalid quantities are rejected without changing stock;
- the ledger records successful transactions;
- layout editing is available for completed friendly facilities but not the Command Hub;
- valid grid destinations, 90-degree rotation, confirm and cancel behavior;
- Credits, market stock, structure rotation and the schema version survive local save/load.

## Device review still required

Automated checks do not prove physical touch ergonomics or sustained performance. Review the quantity controls, market rows, editor panel, RTL layout and one-tap placement on a real Android device before accepting the phase.
