# FieldTrack — Testing Guide

## Automated checks

```bash
npm run verify:core    # Geofence + NFC crypto (no database)
npm run build          # TypeScript + production build
npm run lint           # ESLint
```

Optional load test (dev server must be running):

```bash
npm run load-test
```

## Manual test checklist (Phase 1 acceptance)

### NFC & attendance

- [ ] NFC tap on **Android** opens `/tap?t=...` in browser
- [ ] NFC tap on **iPhone 7+** opens URL
- [ ] GPS permission prompt appears; Allow records location
- [ ] Check-in **inside** territory → green approved
- [ ] Check-in **outside** territory → red rejected with reason
- [ ] Second tap → check-out approved
- [ ] Duplicate check-in without check-out → rejected (409)
- [ ] Invalid/expired NFC token → rejected

### Fraud prevention

- [ ] GPS accuracy > 500m → rejected (or warning per config)
- [ ] Emulator user-agent → rejected
- [ ] Impossible speed between taps → rejected + alert (if enabled)

### Manager dashboard

- [ ] Login: `manager@fieldtrack.demo` / `manager123`
- [ ] Summary cards show counts
- [ ] Live map: green/red/grey pins, territory polygon
- [ ] Heat map shows density after pings exist
- [ ] Alerts: open → acknowledge
- [ ] Attendance history filters + CSV + Excel export

### Admin

- [ ] Login: `admin@fieldtrack.demo` / `admin123`
- [ ] Create employee, assign territory
- [ ] Draw territory polygon on map, save
- [ ] Issue NFC URL, copy to clipboard

### Performance

- [ ] 50 simultaneous tap API calls without 5xx (`npm run load-test`)
- [ ] Heat map renders with 500+ ping points
- [ ] Export 500+ attendance rows (CSV/Excel)

## Test GPS coordinates (Riyadh demo seed)

| Location | Lat | Lng | Expected |
|----------|-----|-----|----------|
| Inside | 24.7 | 46.6975 | Approved |
| Outside | 24.7 | 46.8 | Rejected |

## NFC card writing

1. Admin → NFC → generate URL for employee
2. Use **NFC Tools** (iOS/Android) or NXP TagWriter
3. Write URL record (not plain text)
4. Print employee number on card — **not** the token

Recommended cards: **NTAG213** (works iOS + Android).
