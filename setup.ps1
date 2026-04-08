# Aliyun Server Development Environment Setup Script
# This script installs and configures all necessary development tools

# Set execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force

# Create temp directory
$tempDir = "C:\Temp"
if (-not (Test-Path -Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
}

Write-Host "=== Aliyun Server Development Environment Setup ==="
Write-Host "Start Time: $(Get-Date)"
Write-Host ""

# Function to download file
function Download-File {
    param([string]$Url, [string]$Destination)
    Write-Host "Downloading: $Url"
    Invoke-WebRequest -Uri $Url -OutFile $Destination -UseBasicParsing
}

# Function to install EXE
function Install-EXE {
    param([string]$FilePath, [string]$Arguments = "/s")
    Write-Host "Installing: $FilePath"
    Start-Process -FilePath $FilePath -ArgumentList $Arguments -Wait -NoNewWindow
}

# Function to install MSI
function Install-MSI {
    param([string]$FilePath, [string]$Arguments = "/quiet /norestart")
    Write-Host "Installing: $FilePath"
    Start-Process -FilePath "msiexec.exe" -ArgumentList "/i $FilePath $Arguments" -Wait -NoNewWindow
}

# Function to extract ZIP
function Extract-ZIP {
    param([string]$FilePath, [string]$Destination)
    Write-Host "Extracting: $FilePath"
    Expand-Archive -Path $FilePath -DestinationPath $Destination -Force
}

# Function to add environment variable
function Add-EnvVar {
    param([string]$Name, [string]$Value, [string]$Scope = "Machine")
    Write-Host "Adding env var: $Name = $Value"
    [Environment]::SetEnvironmentVariable($Name, $Value, $Scope)
    Set-Variable -Name $Name -Value $Value -Scope Global
}

# Function to add to PATH
function Add-Path {
    param([string]$Path, [string]$Scope = "Machine")
    $currentPath = [Environment]::GetEnvironmentVariable("PATH", $Scope)
    if (-not $currentPath.Contains($Path)) {
        Write-Host "Adding to PATH: $Path"
        $newPath = "$currentPath;$Path"
        [Environment]::SetEnvironmentVariable("PATH", $newPath, $Scope)
        $env:PATH = $newPath
    }
}

# 1. Install Java 11
Write-Host ""
Write-Host "======================================="
Write-Host "1. Installing Java 11"
Write-Host "======================================="
$javaUrl = "https://download.oracle.com/java/11/archive/jdk-11.0.19_windows-x64_bin.exe"
$javaExe = "$tempDir\jdk-11.0.19.exe"
Download-File -Url $javaUrl -Destination $javaExe
Install-EXE -FilePath $javaExe
$javaHome = "C:\Program Files\Java\jdk-11.0.19"
Add-EnvVar -Name "JAVA_HOME" -Value $javaHome
Add-Path -Path "%JAVA_HOME%\bin"

# 2. Install Maven 3.8.6
Write-Host ""
Write-Host "======================================="
Write-Host "2. Installing Maven 3.8.6"
Write-Host "======================================="
$mavenUrl = "https://downloads.apache.org/maven/maven-3/3.8.6/binaries/apache-maven-3.8.6-bin.zip"
$mavenZip = "$tempDir\apache-maven-3.8.6-bin.zip"
Download-File -Url $mavenUrl -Destination $mavenZip
$mavenDir = "C:\Program Files\Apache"
if (-not (Test-Path -Path $mavenDir)) {
    New-Item -ItemType Directory -Path $mavenDir -Force | Out-Null
}
Extract-ZIP -FilePath $mavenZip -Destination $mavenDir
$mavenHome = "$mavenDir\apache-maven-3.8.6"
Add-EnvVar -Name "MAVEN_HOME" -Value $mavenHome
Add-Path -Path "%MAVEN_HOME%\bin"

# 3. Install Git
Write-Host ""
Write-Host "======================================="
Write-Host "3. Installing Git"
Write-Host "======================================="
$gitUrl = "https://github.com/git-for-windows/git/releases/download/v2.40.0.windows.1/Git-2.40.0-64-bit.exe"
$gitExe = "$tempDir\Git-2.40.0-64-bit.exe"
Download-File -Url $gitUrl -Destination $gitExe
Install-EXE -FilePath $gitExe -Arguments "/VERYSILENT /NORESTART /COMPONENTS=icons,ext,reg,shellhere,assoc,assoc_sh"
$gitBin = "C:\Program Files\Git\bin"
Add-Path -Path $gitBin

# 4. Install MySQL 8.0
Write-Host ""
Write-Host "======================================="
Write-Host "4. Installing MySQL 8.0"
Write-Host "======================================="
Write-Host "Note: MySQL requires GUI setup"
$mysqlUrl = "https://dev.mysql.com/get/Downloads/MySQL-8.0/mysql-8.0.33-winx64.msi"
$mysqlMsi = "$tempDir\mysql-8.0.33-winx64.msi"
Download-File -Url $mysqlUrl -Destination $mysqlMsi
Start-Process -FilePath $mysqlMsi -Wait
$mysqlBin = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
Add-Path -Path $mysqlBin

# 5. Install Redis
Write-Host ""
Write-Host "======================================="
Write-Host "5. Installing Redis"
Write-Host "======================================="
$redisUrl = "https://github.com/tporadowski/redis/releases/download/v5.0.14/Redis-x64-5.0.14.zip"
$redisZip = "$tempDir\Redis-x64-5.0.14.zip"
Download-File -Url $redisUrl -Destination $redisZip
$redisDir = "C:\Redis"
if (-not (Test-Path -Path $redisDir)) {
    New-Item -ItemType Directory -Path $redisDir -Force | Out-Null
}
Extract-ZIP -FilePath $redisZip -Destination $redisDir
Move-Item -Path "$redisDir\Redis-x64-5.0.14\*" -Destination $redisDir -Force
Remove-Item -Path "$redisDir\Redis-x64-5.0.14" -Recurse -Force
Set-Location -Path $redisDir
Write-Host "Installing Redis service"
Start-Process -FilePath ".\redis-server.exe" -ArgumentList "--service-install redis.windows.conf --loglevel verbose --service-name Redis --port 6379" -Wait -NoNewWindow
Write-Host "Starting Redis service"
Start-Process -FilePath ".\redis-server.exe" -ArgumentList "--service-start" -Wait -NoNewWindow
Add-Path -Path $redisDir

# 6. Install Consul
Write-Host ""
Write-Host "======================================="
Write-Host "6. Installing Consul"
Write-Host "======================================="
$consulUrl = "https://releases.hashicorp.com/consul/1.15.2/consul_1.15.2_windows_amd64.zip"
$consulZip = "$tempDir\consul_1.15.2_windows_amd64.zip"
Download-File -Url $consulUrl -Destination $consulZip
$consulDir = "C:\Consul"
if (-not (Test-Path -Path $consulDir)) {
    New-Item -ItemType Directory -Path $consulDir -Force | Out-Null
}
Extract-ZIP -FilePath $consulZip -Destination $consulDir
Add-Path -Path $consulDir

# 7. Install VS Code
Write-Host ""
Write-Host "======================================="
Write-Host "7. Installing VS Code"
Write-Host "======================================="
$vscodeUrl = "https://code.visualstudio.com/sha/download?build=stable&os=win32-x64-user"
$vscodeExe = "$tempDir\VSCodeSetup-x64.exe"
Download-File -Url $vscodeUrl -Destination $vscodeExe
Install-EXE -FilePath $vscodeExe -Arguments "/verysilent /norestart /mergetasks=!runcode"

# 8. Install Postman
Write-Host ""
Write-Host "======================================="
Write-Host "8. Installing Postman"
Write-Host "======================================="
Write-Host "Note: Postman requires GUI setup"
$postmanUrl = "https://dl.pstmn.io/download/latest/win64"
$postmanExe = "$tempDir\Postman-win64-latest.exe"
Download-File -Url $postmanUrl -Destination $postmanExe
Start-Process -FilePath $postmanExe -Wait

# 9. Create project directory
Write-Host ""
Write-Host "======================================="
Write-Host "9. Creating project directory"
Write-Host "======================================="
$projectDir = "D:\projects\autosys"
if (-not (Test-Path -Path $projectDir)) {
    New-Item -ItemType Directory -Path $projectDir -Force | Out-Null
    Write-Host "Created: $projectDir"
}

# 10. Cleanup
Write-Host ""
Write-Host "======================================="
Write-Host "10. Cleaning up"
Write-Host "======================================="
Remove-Item -Path $tempDir -Recurse -Force
Write-Host "Cleanup complete"

# 11. Configure Git
Write-Host ""
Write-Host "======================================="
Write-Host "11. Configuring Git"
Write-Host "======================================="
git config --global user.name "AutoSys Developer"
git config --global user.email "developer@autosys.com"
Write-Host "Git configured"

Write-Host ""
Write-Host "=== Setup Complete ==="
Write-Host "End Time: $(Get-Date)"
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. Create MySQL database: mysql -u root -p"
Write-Host "   CREATE DATABASE ecommerce_autosys CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
Write-Host "2. Start Consul: consul agent -dev"
Write-Host "3. Clone project: git clone [your-repo-url]"
Write-Host "4. Build project: cd $projectDir/cloud-server; mvn install -DskipTests"
Write-Host "5. Run service: cd user-service; mvn spring-boot:run"
Write-Host ""
Write-Host "See README.md for more details"
