from pathlib import Path
import plistlib
import json
import re
R=Path(__file__).resolve().parents[1]
gradle=(R/'mobile_app/android/app/build.gradle.kts').read_text()
assert 'signingConfigs.getByName("debug")' not in gradle
assert 'signingConfig = signingConfigs.getByName("release")' in gradle
assert 'productionApplicationId' in gradle and 'androiddebugkey' in gradle
assert 'com.example.surviwer' not in gradle
project=(R/'mobile_app/ios/Runner.xcodeproj/project.pbxproj').read_text()
assert 'verify_release.sh' in project
scripts=[json.loads(match.group(1)) for match in re.finditer(r'shellScript = ("(?:\\.|[^"\\])*");',project)]
assert any(script.startswith('/bin/sh "$SRCROOT/Flutter/verify_release.sh"\n') for script in scripts)
assert '$(VESSEL_PRODUCTION_BUNDLE_ID)' in project
assert 'com.example.surviwer' not in project
plist=plistlib.loads((R/'mobile_app/ios/Runner/Info.plist').read_bytes())
assert plist['NSCameraUsageDescription'] and plist['NSPhotoLibraryUsageDescription']
assert plist['CFBundleDisplayName']=='Vessel Draft Survey'
print('Android/iOS release signing, identity gates and privacy declarations passed.')
