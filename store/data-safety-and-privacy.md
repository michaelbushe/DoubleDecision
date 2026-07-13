# Data safety & privacy answers

Pre-filled answers for each store's privacy questionnaire. Because Double
Decision collects and transmits **no** data, these are almost entirely "no".

---

## Google Play — Data safety form

**Does your app collect or share any of the required user data types?** → **No.**

- Data collected: **None**
- Data shared: **None**
- Is all user data encrypted in transit? → N/A (no data leaves the device)
- Do you provide a way for users to request data deletion? → Users can clear all
  data by uninstalling the app or clearing app storage; nothing is held off
  device.
- Privacy policy URL: (your hosted `store/privacy-policy.md`)

**Ads:** Contains ads → **No.**
**In-app purchases:** → **No.**

## Google Play — App content

- Target audience & content: choose the age groups you intend; app is suitable
  for all ages. Not "designed for children" if you don't want the extra
  Families policy requirements — otherwise you may target all ages.
- Government app: No. News app: No. COVID-19 app: No.
- Data safety: as above (none).
- Financial features: None.

---

## Apple — App Privacy ("Privacy Nutrition Label")

**Data Collection:** "Data Not Collected." Confirm the app does **not** collect
any data.

- Tracking (ATT): **No** — the app does not track and links no data to identity.
  (This matches `NSPrivacyTracking = false` in `PrivacyInfo.xcprivacy`.)
- Third-party SDKs that collect data: **None.**

**Privacy manifest:** `ios/Runner/PrivacyInfo.xcprivacy` declares no collected
data, no tracking, and the required-reason API usage (UserDefaults +
Flutter-engine file-timestamp / boot-time / disk-space reasons).

**Export compliance (encryption):** The app uses no proprietary or non-exempt
encryption. In `ios/Runner/Info.plist` you may set
`ITSAppUsesNonExemptEncryption = NO` to skip the export-compliance prompt at
upload. (Not pre-set here so you can confirm it consciously.)

---

## Microsoft Store — Privacy

- Privacy policy URL: required (host `store/privacy-policy.md`).
- The app does not collect data; declare accordingly in the submission's
  "Privacy" section.

---

## Summary (true for every store)

| Question                    | Answer |
| --------------------------- | ------ |
| Collects personal data      | No     |
| Shares data with third parties | No  |
| Contains ads                | No     |
| In-app purchases            | No     |
| Uses tracking / advertising ID | No  |
| Network access required     | No     |
| Requests device permissions | No     |
