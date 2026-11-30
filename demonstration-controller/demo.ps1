# this is going to be the entry or starting point for the demo controls and watching everything work
#demo-controller importance
# just run .\demonstration-controller\demo.ps1 in powershell
# ^^ if given error run - Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Wrtite-Host is just a command that displays text directly into the PowerShell terminal
Write-Host ""
Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Black
Write-Host "            SANITATION COMPANY" -ForegroundColor DarkRed
Write-Host "  ClickFix and Defensive Security Demonstration " -ForegroundColor DarkRed
Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Black
Write-Host ""
Write-Host " Welcome to your local Sanitation Company!" 
Write-Host " This is a controller that will guide our demonstration to how a ClickFix will attack and how to defend against it! :^)" -ForegroundColor DarkGray
Write-Host ""

# Controller Configuration

#  basic information about our demonstration
$companyName = "Sanitation Company"
$controllerVersion = "1.0"

# ==========================================

# these are literally just the commands we'd run, except it'll all be done here

function Start-Demo {
    Write-Host "Starting all containers (docker compose up -d)..." -ForegroundColor DarkGray
    docker compose up -d
}

function Test-Health {
    Write-Host "Checking container status..." -ForegroundColor DarkGray
    docker compose ps
}

function Stop-Demo {
    Write-Host "Stopping all containers (docker compose down)..." -ForegroundColor DarkGray
    docker compose down
}

# Opens the ClickFix demonstration page for the presenter to show.
# This only displays the page. It does not run any copied commands.
function Invoke-Attack {
    Write-Host "Opening the ClickFix demonstration page..." -ForegroundColor DarkGray
    Start-Process "http://localhost:80"

    Write-Host ""
    Write-Host "DEMONSTRATION:" -ForegroundColor DarkRed
    Write-Host " 1. Show the visitor-facing demonstration page."
    Write-Host " 2. Explain how a fake system-fix message can trick someone."
    Write-Host " 3. Return here and select option 4 to run the harmless detection test."
    Write-Host ""
}

# this one is new: it's our Wazuh SIEM detection check. Instead of us typing three
# separate commands by hand during the live demo (easy to fumble), this does it all:
# it triggers the payload the same way the lure page would, gives Wazuh a few seconds
# to receive the forwarded log over syslog, then pulls out just the part of Wazuh's
# alert log that matches our custom rule (100100), so you can show it on screen.
# This checks whether Wazuh detects our harmless demonstration event.

function Test-WazuhDetection {

    # Display a clean title for the classroom demonstration.
    Clear-Host
    Write-Host ""
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Cyan
    Write-Host "           WAZUH SIEM - DETECTION DEMO" -ForegroundColor Cyan
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Cyan
    Write-Host ""

    # Count existing Rule 100100 alerts before starting.
    # This lets us check whether THIS test creates a new alert.
    $beforeOutput = docker exec defense-container sh -c "grep -c 'Rule: 100100' /var/ossec/logs/alerts/alerts.log || true"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Could not access the Wazuh alert log." -ForegroundColor Red
        return
    }

    $beforeCount = [int]($beforeOutput | Select-Object -Last 1)

    # STEP 1: Send the harmless demonstration event.
    Write-Host "[1/3] GENERATING DEMONSTRATION EVENT" -ForegroundColor Cyan
    Write-Host "     Sending a request to the local demonstration website..."

    try {
        $response = Invoke-WebRequest "http://localhost/executed" -UseBasicParsing -ErrorAction Stop

        if ($response.StatusCode -eq 200) {
            Write-Host "     [OK] Demonstration event successfully submitted." -ForegroundColor Green
        }
    }
    catch {
        Write-Host "     [FAILED] Could not reach the demonstration website." -ForegroundColor Red
        Write-Host "     Check whether the Docker environment is running." -ForegroundColor Yellow
        return
    }

    Write-Host ""

    # STEP 2: Allow the log forwarder and Wazuh to process the event.
    Write-Host "[2/3] FORWARDING AND PROCESSING" -ForegroundColor Cyan
    Write-Host "     Waiting for Wazuh to process the event..."
    Start-Sleep -Seconds 5

    Write-Host "     [OK] Processing wait completed." -ForegroundColor Green
    Write-Host ""

    # STEP 3: Check whether a new custom alert was generated.
    Write-Host "[3/3] CHECKING CUSTOM DETECTION RULE" -ForegroundColor Cyan

    $afterOutput = docker exec defense-container sh -c "grep -c 'Rule: 100100' /var/ossec/logs/alerts/alerts.log || true"

    if ($LASTEXITCODE -ne 0) {
        Write-Host "     [FAILED] Could not read the Wazuh alert log." -ForegroundColor Red
        return
    }

    $afterCount = [int]($afterOutput | Select-Object -Last 1)

    if ($afterCount -gt $beforeCount) {

        # Retrieve only the most recent matching alert.
        $latestAlert = docker exec defense-container sh -c "grep -A 2 'Rule: 100100' /var/ossec/logs/alerts/alerts.log | tail -n 3"      
        Write-Host "     [OK] A new Rule 100100 alert was generated!" -ForegroundColor Green
        Write-Host ""

        # Display the important detection information.
        Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green
        Write-Host "               DETECTION DETAILS" -ForegroundColor Green
        Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green

        Write-Host "  Rule ID:      100100" -ForegroundColor White
        Write-Host "  Severity:     Level 10" -ForegroundColor White
        Write-Host "  Event:        PAYLOAD_EXECUTED" -ForegroundColor White
        Write-Host "  Result:       SUCCESS" -ForegroundColor Green

        Write-Host ""
        Write-Host "  LATEST WAZUH ALERT" -ForegroundColor Cyan
        Write-Host "  ----------------------------------------------" -ForegroundColor DarkGray

        $latestAlert | ForEach-Object {
            Write-Host "  $_" -ForegroundColor Gray
        }

        Write-Host ""
        Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green
        Write-Host "             DETECTION SUCCESSFUL" -ForegroundColor Green
        Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green
        Write-Host "  RECOMMENDED NEXT STEPS (Incident Response)" -ForegroundColor Yellow
        Write-Host "  ----------------------------------------------" -ForegroundColor DarkGray
        Write-Host "  1. Isolate the affected workstation from the network." -ForegroundColor Gray
        Write-Host "  2. Terminate the malicious process / kill the shell session." -ForegroundColor Gray
        Write-Host "  3. Reset credentials used on the affected machine." -ForegroundColor Gray
        Write-Host "  4. Review Wazuh alert history for related activity from this host." -ForegroundColor Gray
        Write-Host "  (Note: Wazuh supports automated Active Response for steps 1-2;" -ForegroundColor DarkGray
        Write-Host "   this demo focuses on detection, so these steps are manual.)" -ForegroundColor DarkGray
        Write-Host ""
        Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green
    }
    else {
        Write-Host "     [FAILED] No new Rule 100100 alert was detected." -ForegroundColor Red
        Write-Host ""
        Write-Host "     Things to check:" -ForegroundColor Yellow
        Write-Host "     - Is the Wazuh Manager running?"
        Write-Host "     - Is the log-forwarder running?"
        Write-Host "     - Is custom Rule 100100 loaded?"
    }

    Write-Host ""
}



function Test-Defenses {

    Clear-Host

    $logFile = "demonstration-controller\defense-check-log.txt"
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    # Start a new section in the evidence log.
    "=== Security verification: $timestamp ===" | Out-File $logFile -Append

    Write-Host ""
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Cyan
    Write-Host "          SECURITY CONTROL VERIFICATION" -ForegroundColor Cyan
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Cyan
    Write-Host ""

    # ------------------------------------------------
    # PART 1: EMAIL AUTHENTICATION
    # ------------------------------------------------

    Write-Host "[1/2] EMAIL AUTHENTICATION" -ForegroundColor Cyan
    Write-Host "     Checking the company's DNS authentication records..."
    Write-Host ""

    $emailChecks = @(
        @{ Name = "SPF"; Record = "sanitationcompany.local" }
        @{ Name = "DKIM"; Record = "mail._domainkey.sanitationcompany.local" }
        @{ Name = "DMARC"; Record = "_dmarc.sanitationcompany.local" }
    )

    foreach ($check in $emailChecks) {

        $result = docker exec dns-container dig "@127.0.0.1" TXT $check.Record +short

        if ($LASTEXITCODE -eq 0 -and $result) {
            Write-Host "     [FOUND] $($check.Name)" -ForegroundColor Green
            $result | ForEach-Object {
                Write-Host "             $_" -ForegroundColor Gray
            }
        }
        else {
            Write-Host "     [NOT FOUND] $($check.Name)" -ForegroundColor Yellow
        }

        "[$($check.Name)] $($result -join ' ')" | Out-File $logFile -Append
    }

    Write-Host ""

    # ------------------------------------------------
    # PART 2: EMPLOYEE LEAST PRIVILEGE
    # ------------------------------------------------

    Write-Host "[2/2] EMPLOYEE PERMISSIONS" -ForegroundColor Cyan
    Write-Host "     Checking the business machine's user account..."
    Write-Host ""

    # Display the employee's identity and group memberships.
    $identity = docker exec business-container id

    if ($LASTEXITCODE -ne 0) {
        Write-Host "     [FAILED] Could not inspect the employee account." -ForegroundColor Red
        return
    }

    Write-Host "     USER IDENTITY:" -ForegroundColor White
    Write-Host "     $identity" -ForegroundColor Gray
    $identity | Out-File $logFile -Append

    # Check whether the employee is running as root.
    $userId = docker exec business-container id -u

    if ($LASTEXITCODE -eq 0 -and "$userId".Trim() -ne "0") {
        Write-Host ""
        Write-Host "     [PASS] Employee is NOT running as root." -ForegroundColor Green
    }
    else {
        Write-Host ""
        Write-Host "     [WARNING] Employee is running as root or could not be verified." -ForegroundColor Red
    }

    # Check access to the root user's home directory.
    # This checks permissions without changing any files.
    $rootAccess = docker exec business-container sh -c 'if [ -x /root ]; then echo ACCESSIBLE; else echo BLOCKED; fi'

    if ($LASTEXITCODE -eq 0 -and "$rootAccess".Trim() -eq "BLOCKED") {
        Write-Host "     [PASS] Root home directory access is restricted." -ForegroundColor Green
    }
    else {
        Write-Host "     [INFO] Root home directory is accessible or could not be verified." -ForegroundColor Yellow
    }

    # Check whether the employee can write to the protected password file.
    # This is a permission check only. It does not modify the file.
    $shadowAccess = docker exec business-container sh -c 'if [ -w /etc/shadow ]; then echo WRITABLE; else echo NOT_WRITABLE; fi'

    if ($LASTEXITCODE -eq 0 -and "$shadowAccess".Trim() -eq "NOT_WRITABLE") {
        Write-Host "     [PASS] Employee cannot write to /etc/shadow." -ForegroundColor Green
    }
    else {
        Write-Host "     [WARNING] Protected file permissions could not be confirmed." -ForegroundColor Yellow
    }

    # Save the employee permission results.
    "Employee identity: $identity" | Out-File $logFile -Append
    "Root directory access: $rootAccess" | Out-File $logFile -Append
    "Password file write access: $shadowAccess" | Out-File $logFile -Append

    Write-Host ""
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green
    Write-Host "          SECURITY CHECKS COMPLETED" -ForegroundColor Green
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Green
    Write-Host ""
    Write-Host "Results saved to: $logFile" -ForegroundColor DarkGray
    Write-Host ""
}


function Save-Evidence {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $evidenceFolder = "demonstration-controller\evidence-$timestamp"
    New-Item -ItemType Directory -Path $evidenceFolder | Out-Null

    Write-Host "Saving container status and logs to $evidenceFolder..." -ForegroundColor DarkGray
    docker compose ps | Out-File "$evidenceFolder\container-status.txt"
    docker logs attack-container | Out-File "$evidenceFolder\attack-container-log.txt"
    docker logs defense-container --tail 100 | Out-File "$evidenceFolder\defense-container-log.txt"
    docker exec defense-container grep -A 15 "100100" /var/ossec/logs/alerts/alerts.log | Out-File "$evidenceFolder\wazuh-alert.txt"
    docker exec mailbox-container cat /mailbox-data/inbox.eml | Out-File "$evidenceFolder\inbox-eml.txt"

    Write-Host "Done. Evidence saved to $evidenceFolder" -ForegroundColor DarkGray
}

# ==========================================
# Main Demonstration Menu

do {
    
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor DarkRed
    Write-Host "              SANITATION COMPANY" -ForegroundColor DarkRed
    Write-Host "       CLICKFIX and DEFENSIVE SECURITY DEMONSTRATION" -ForegroundColor DarkRed
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor DarkRed

    Write-Host ""
    Write-Host "  Welcome to the Sanitation Company security lab!" -ForegroundColor White
    Write-Host "  [1] Start the demonstration environment"
    Write-Host "  [2] Check container status and health"

    Write-Host ""
    Write-Host "  [3] Open the ClickFix demonstration website"
    Write-Host "  [4] Run the harmless event and show Wazuh detection"

    Write-Host ""
    Write-Host "  [5] Verify email authentication and employee permissions"

    Write-Host ""
    Write-Host "  [6] Collect demonstration evidence"
    Write-Host "  [7] Stop the demonstration environment"

    Write-Host ""
    Write-Host "  [0] Exit"
    Write-Host ""
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor DarkRed
    Write-Host ""

    Write-Host ""


    # this just asks the presenter to type a number and store it in a variable
    $choice = Read-Host "Select an option"

    # this will check which option was chosen and run the matching block
    switch ($choice) {

    "1" {
        Start-Demo
    }

    "2" {
        Test-Health
    }

    "3" {
        Invoke-Attack
    }

    "4" {
        Test-WazuhDetection
    }

    "5" {
        Test-Defenses
    }

    "6" {
        Save-Evidence
    }

    "7" {
        Stop-Demo
    }

    "0" {
        Write-Host "Exiting the demonstration controller." -ForegroundColor DarkGray
    }

    default {
        Write-Host "Invalid selection. Please choose a number from the menu." -ForegroundColor DarkGray
    }
}
} while ($choice -ne "0")

# this this makes it a full lopp as long as it isn't zero