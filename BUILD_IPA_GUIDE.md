# How to Build and Share an IPA File

## Important Notes

⚠️ **iOS apps cannot be shared as easily as Android APKs.** iOS has strict security requirements:

1. **Code Signing Required**: You need an Apple Developer account (free or paid)
2. **Device Registration**: For ad-hoc distribution, device UDIDs must be registered
3. **No Universal Sharing**: Unlike Android APKs, iOS IPAs can't be installed on any device without proper setup

## Option 1: Create IPA via Xcode (Recommended)

### Step 1: Configure Code Signing
1. Open the project in Xcode
2. Select the project in the navigator
3. Select the **GuidedCaptureSample** target
4. Go to **Signing & Capabilities** tab
5. Check **"Automatically manage signing"**
6. Select your **Team**

### Step 2: Archive the App
1. In Xcode, go to **Product > Archive**
2. Wait for the archive to complete
3. The Organizer window will open automatically

### Step 3: Export IPA
1. In the Organizer, select your archive
2. Click **Distribute App**
3. Choose **Ad Hoc** (for testing on specific devices)
4. Select your team and provisioning profile
5. Click **Export**
6. Choose a location to save the IPA

### Step 4: Share the IPA
- The IPA file will be in the folder you selected
- **Note**: Recipients need to have their device UDID registered in your provisioning profile

## Option 2: Use the Build Script

I've created a script (`build_ipa.sh`) that automates the process:

```bash
./build_ipa.sh
```

**Before running:**
1. Make sure code signing is set up in Xcode
2. The script will prompt you to add your Team ID to `build/ExportOptions.plist`

## Option 3: TestFlight (Best for Sharing)

TestFlight is the easiest way to share iOS apps for testing:

1. **Archive** the app in Xcode (Product > Archive)
2. In Organizer, click **Distribute App**
3. Choose **App Store Connect**
4. Upload to TestFlight
5. Add testers via email (up to 10,000 external testers)
6. Testers install via the TestFlight app

**Requirements:**
- Apple Developer Program membership ($99/year)
- App Store Connect account

## Option 4: Enterprise Distribution

If you have an Enterprise Developer account:
- You can distribute IPAs without device registration
- Requires Enterprise Developer Program ($299/year)

## Limitations

❌ **You CANNOT:**
- Share an IPA that works on any device without proper setup
- Install IPAs without code signing (like Android APKs)
- Bypass Apple's security requirements

✅ **You CAN:**
- Share with registered devices (ad-hoc)
- Use TestFlight for beta testing
- Distribute through the App Store

## Finding Your Team ID

1. Open Xcode
2. Go to **Xcode > Preferences > Accounts**
3. Select your Apple ID
4. Click on your team
5. The Team ID is shown (format: `XXXXXXXXXX`)

## Device UDID Registration (for Ad-Hoc)

1. Connect device to Mac
2. Open Xcode > Window > Devices and Simulators
3. Select your device
4. Copy the Identifier (UDID)
5. Add it to your provisioning profile in Apple Developer portal

