#!/bin/bash

# Script to build an IPA file for ad-hoc distribution
# Note: This requires proper code signing setup in Xcode

PROJECT_PATH="GuidedCaptureSample/GuidedCaptureSample.xcodeproj"
SCHEME="GuidedCaptureSample"
CONFIGURATION="Release"
ARCHIVE_PATH="build/GuidedCaptureSample.xcarchive"
EXPORT_PATH="build/export"
IPA_PATH="build/GuidedCaptureSample.ipa"

echo "Building IPA for GuidedCaptureSample..."
echo ""

# Clean build folder
echo "Cleaning build folder..."
rm -rf build
mkdir -p build

# Archive the app
echo "Archiving the app..."
xcodebuild archive \
    -project "$PROJECT_PATH" \
    -scheme "$SCHEME" \
    -configuration "$CONFIGURATION" \
    -archivePath "$ARCHIVE_PATH" \
    -allowProvisioningUpdates

if [ $? -ne 0 ]; then
    echo "❌ Archive failed. Make sure:"
    echo "   1. You have set up code signing in Xcode"
    echo "   2. You have selected a valid development team"
    echo "   3. Your device is connected (if needed)"
    exit 1
fi

# Extract Team ID from the archive
echo "Extracting Team ID from archive..."
TEAM_ID=$(/usr/libexec/PlistBuddy -c "Print :ApplicationProperties:Team" "$ARCHIVE_PATH/Info.plist" 2>/dev/null)

if [ -z "$TEAM_ID" ]; then
    echo "⚠️  Could not automatically extract Team ID from archive."
    echo "   Finding Team ID from Xcode project..."
    # Try to get it from the project settings
    TEAM_ID=$(xcodebuild -showBuildSettings -project "$PROJECT_PATH" -scheme "$SCHEME" 2>/dev/null | grep "DEVELOPMENT_TEAM" | head -1 | sed 's/.*= *//' | tr -d ' ')
fi

if [ -z "$TEAM_ID" ]; then
    echo "❌ Could not find Team ID automatically."
    echo ""
    echo "Please find your Team ID using one of these methods:"
    echo "   1. In Xcode: Xcode > Preferences > Accounts > Select your team"
    echo "   2. Or check the archive: $ARCHIVE_PATH/Info.plist (look for 'Team' key)"
    echo ""
    read -p "Enter your Team ID: " TEAM_ID
fi

if [ -z "$TEAM_ID" ]; then
    echo "❌ Team ID is required. Exiting."
    exit 1
fi

echo "✅ Found Team ID: $TEAM_ID"
echo ""

# Create export options plist for ad-hoc distribution
echo "Creating export options..."
cat > build/ExportOptions.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>debugging</string>
    <key>teamID</key>
    <string>$TEAM_ID</string>
    <key>compileBitcode</key>
    <false/>
    <key>uploadSymbols</key>
    <false/>
</dict>
</plist>
EOF

# Export IPA
echo "Exporting IPA..."
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportPath "$EXPORT_PATH" \
    -exportOptionsPlist "build/ExportOptions.plist" \
    -allowProvisioningUpdates

if [ $? -ne 0 ]; then
    echo "❌ Export failed. Check the error messages above."
    exit 1
fi

# Move IPA to a more accessible location
if [ -f "$EXPORT_PATH/GuidedCaptureSample.ipa" ]; then
    mv "$EXPORT_PATH/GuidedCaptureSample.ipa" "$IPA_PATH"
    echo ""
    echo "✅ IPA created successfully!"
    echo "📍 Location: $IPA_PATH"
    echo ""
    echo "📱 To install on a device:"
    echo "   1. Transfer the IPA file to the device"
    echo "   2. Use a tool like Apple Configurator 2 or 3uTools"
    echo "   3. Or use Xcode: Window > Devices and Simulators > Install app"
    echo ""
    echo "⚠️  Note: Ad-hoc distribution requires the device UDID to be registered"
    echo "   in your Apple Developer account provisioning profile."
else
    echo "❌ IPA file not found at expected location"
    exit 1
fi

