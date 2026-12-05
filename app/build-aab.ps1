# Build a signed Android App Bundle (AAB) for Google Play without Gradle.
# Usage: pwsh -File app\build-aab.ps1
$ErrorActionPreference = 'Stop'
$app = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $app
$sdk = Join-Path $root '.tools\android-sdk'
$jdkRoot = Join-Path $root '.tools\jdk'
$javaHome = if ($env:JAVA_HOME -and (Test-Path $env:JAVA_HOME)) { $env:JAVA_HOME } else { (Get-ChildItem $jdkRoot -Directory | Select-Object -First 1 -ExpandProperty FullName) }
$javac = Join-Path $javaHome 'bin\javac.exe'
$java = Join-Path $javaHome 'bin\java.exe'
$jarsigner = Join-Path $javaHome 'bin\jarsigner.exe'
$androidJar = Join-Path $sdk 'platforms\android-35\android.jar'
$buildTools = Join-Path $sdk 'build-tools\35.0.0'
$aapt2 = Join-Path $buildTools 'aapt2.exe'
$d8 = Join-Path $buildTools 'd8.bat'
$bundletool = Join-Path $root '.tools\bundletool-all.jar'
$release = Join-Path $root 'release'
$ks = Join-Path $release 'cocalculator-upload.jks'
$pwFile = Join-Path $release 'KEYSTORE-PASSWORD.txt'
$build = Join-Path $app 'build'
$protoApk = Join-Path $build 'proto.apk'
$protoDir = Join-Path $build 'proto'
$module = Join-Path $build 'bundle\base'
$moduleZip = Join-Path $build 'base.zip'
$manifestXml = [xml](Get-Content (Join-Path $app 'AndroidManifest.xml'))
$versionName = $manifestXml.manifest.versionName
$out = Join-Path $root ("C.O-CALCULATOR-$versionName.aab")

foreach ($tool in @($javac, $java, $jarsigner, $androidJar, $aapt2, $d8, $bundletool, $ks, $pwFile)) {
    if (!(Test-Path $tool)) { throw "Missing build tool or signing file: $tool" }
}
$pw = (Get-Content $pwFile -Raw).Trim()

Remove-Item $protoApk, $protoDir, (Join-Path $build 'bundle'), (Join-Path $build 'classes'), (Join-Path $build 'gen'), (Join-Path $build 'dex'), (Join-Path $build 'aab-res.zip') -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path (Join-Path $build 'classes'), (Join-Path $build 'gen'), (Join-Path $build 'dex'), $module, (Join-Path $module 'manifest'), (Join-Path $module 'dex') | Out-Null

Write-Host '1/7  Compiling resources'
& $aapt2 compile --dir (Join-Path $app 'res') -o (Join-Path $build 'aab-res.zip')
if ($LASTEXITCODE -ne 0) { throw 'aapt2 compile failed' }

Write-Host '2/7  Linking proto resources'
& $aapt2 link --proto-format -o $protoApk -I $androidJar `
    --manifest (Join-Path $app 'AndroidManifest.xml') -R (Join-Path $build 'aab-res.zip') `
    -A (Join-Path $app 'assets') --java (Join-Path $build 'gen') --auto-add-overlay `
    --min-sdk-version 23 --target-sdk-version 35 -0 .ttf
if ($LASTEXITCODE -ne 0) { throw 'aapt2 proto link failed' }

Write-Host '3/7  Compiling Java and dexing'
$sources = Get-ChildItem (Join-Path $app 'src') -Recurse -Filter *.java | ForEach-Object { $_.FullName }
$rjava = Get-ChildItem (Join-Path $build 'gen') -Recurse -Filter R.java -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }
& $javac -encoding UTF-8 -source 17 -target 17 -classpath $androidJar -d (Join-Path $build 'classes') (@($sources) + @($rjava))
if ($LASTEXITCODE -ne 0) { throw 'javac failed' }
$classFiles = Get-ChildItem (Join-Path $build 'classes') -Recurse -Filter *.class | ForEach-Object { $_.FullName }
& $d8 --release --lib $androidJar --min-api 23 --output (Join-Path $build 'dex') $classFiles
if ($LASTEXITCODE -ne 0) { throw 'd8 failed' }

Write-Host '4/7  Assembling bundle module'
Expand-Archive -Path $protoApk -DestinationPath $protoDir -Force
Copy-Item (Join-Path $protoDir 'AndroidManifest.xml') (Join-Path $module 'manifest\AndroidManifest.xml') -Force
Copy-Item (Join-Path $protoDir 'resources.pb') (Join-Path $module 'resources.pb') -Force
if (Test-Path (Join-Path $protoDir 'res')) {
    Copy-Item (Join-Path $protoDir 'res') (Join-Path $module 'res') -Recurse -Force
}
if (Test-Path (Join-Path $protoDir 'assets')) {
    Copy-Item (Join-Path $protoDir 'assets') (Join-Path $module 'assets') -Recurse -Force
}
Copy-Item (Join-Path $build 'dex\classes.dex') (Join-Path $module 'dex\classes.dex') -Force
Add-Type -AssemblyName System.IO.Compression.FileSystem
if (Test-Path $moduleZip) { Remove-Item $moduleZip -Force }
[System.IO.Compression.ZipFile]::CreateFromDirectory($module, $moduleZip)

Write-Host '5/7  Building AAB'
if (Test-Path $out) { Remove-Item $out -Force }
& $java -jar $bundletool build-bundle --modules=$moduleZip --output=$out --overwrite
if ($LASTEXITCODE -ne 0) { throw 'bundletool build-bundle failed' }

Write-Host '6/7  Signing AAB'
& $jarsigner -sigalg SHA256withRSA -digestalg SHA-256 -keystore $ks -storepass $pw -keypass $pw $out cocalculator
if ($LASTEXITCODE -ne 0) { throw 'jarsigner failed' }

Write-Host '7/7  Validating AAB'
& $java -jar $bundletool validate --bundle=$out
if ($LASTEXITCODE -ne 0) { throw 'bundletool validate failed' }
Write-Host "Built $out"


