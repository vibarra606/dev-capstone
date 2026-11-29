# this is going to be the entry or starting point for the demo controls and watching everything work
#demo-controller importance

# Wrtite-Host is just a command that displays text directly into the PowerShell terminal
Write-Host ""
Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Black
Write-Host "  ClickFix Demonstration Controller" -ForegroundColor DarkRed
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

function Invoke-Attack {
    Write-Host "Opening the ClickFix lure page in your browser..." -ForegroundColor DarkGray
    Start-Process "http://localhost:80"
    Write-Host ""
    Write-Host "DEMO STEPS (perform manually):" -ForegroundColor DarkRed
    Write-Host " 1. On the lure page, click 'Copy Fix Command'"
    Write-Host " 2. Press Win+R, paste, and hit Enter (this runs the payload)"
    Write-Host " 3. Switch back here and run option 4 to show detection/defenses"
    Write-Host ""
}

function Test-Defenses {
    $logFile = "demonstration-controller\defense-check-log.txt"
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    Write-Host "Checking email authentication (SPF/DKIM/DMARC)..." -ForegroundColor DarkGray
    "=== Defense check: $timestamp ===" | Out-File $logFile -Append
    docker exec dns-container dig "@127.0.0.1" TXT sanitationcompany.local +short | Tee-Object -FilePath $logFile -Append
    docker exec dns-container dig "@127.0.0.1" TXT mail._domainkey.sanitationcompany.local +short | Tee-Object -FilePath $logFile -Append
    docker exec dns-container dig "@127.0.0.1" TXT _dmarc.sanitationcompany.local +short | Tee-Object -FilePath $logFile -Append

    Write-Host ""
    Write-Host "Checking business-box is running as non-root..." -ForegroundColor DarkGray
    docker exec business-container whoami | Tee-Object -FilePath $logFile -Append
    "" | Out-File $logFile -Append
}

function Save-Evidence {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $evidenceFolder = "demonstration-controller\evidence-$timestamp"
    New-Item -ItemType Directory -Path $evidenceFolder | Out-Null

    Write-Host "Saving container status and logs to $evidenceFolder..." -ForegroundColor DarkGray
    docker compose ps | Out-File "$evidenceFolder\container-status.txt"
    docker logs attack-container | Out-File "$evidenceFolder\attack-container-log.txt"
    docker logs defense-container --tail 100 | Out-File "$evidenceFolder\defense-container-log.txt"
    docker exec mailbox-container cat /mailbox-data/inbox.eml | Out-File "$evidenceFolder\inbox-eml.txt"

    Write-Host "Done. Evidence saved to $evidenceFolder" -ForegroundColor DarkGray
}

# ==========================================
# Main Demonstration Menu

do {
    Write-Host ""
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Black
    Write-Host "  DEMONSTRATION MENU   "              -ForegroundColor DarkRed
    Write-Host "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~" -ForegroundColor Black

    Write-Host ""
    Write-Host "Company: $companyName"
    Write-Host "Controller Version: $controllerVersion"
    Write-Host ""

    Write-Host "1. Start Demonstration Environment"
    Write-Host "2. Check Environment Health"
    Write-Host "3. Run ClickFix Attack Demonstration"
    Write-Host "4. Verify Defensive Security Controls"
    Write-Host "5. Collect Demonstration Evidence"
    Write-Host "6. Stop Demonstration Environment"
    Write-Host "0. Exit"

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
        Test-Defenses
    }

    "5" {
        Save-Evidence
    }

    "6" {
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