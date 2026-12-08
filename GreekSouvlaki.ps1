
# ==========================================
# GREEK SOUVLAKI & DONER GAME
# PowerShell WinForms GUI
# ==========================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$script:Money = 20
$script:Score = 0
$script:Level = 1
$script:OrderCount = 0
$script:Order = $null
$script:SelectedIngredients = @()

# Main window
$form = New-Object System.Windows.Forms.Form
$form.Text = "Greek Souvlaki & Doner Game"
$form.Size = New-Object System.Drawing.Size(850,650)
$form.StartPosition = "CenterScreen"
$form.BackColor = [Drawing.Color]::FromArgb(245,239,220)

# Header
$header = New-Object System.Windows.Forms.Label
$header.Text = "🇬🇷 GREEK SOUVLAKI & DONER"
$header.Font = New-Object Drawing.Font("Arial",22,[Drawing.FontStyle]::Bold)
$header.ForeColor = [Drawing.Color]::DarkRed
$header.Location = New-Object Drawing.Point(170,15)
$header.Size = New-Object Drawing.Size(550,45)
$form.Controls.Add($header)

# Money
$moneyLabel = New-Object Windows.Forms.Label
$moneyLabel.Location = New-Object Drawing.Point(25,75)
$moneyLabel.Size = New-Object Drawing.Size(250,30)
$moneyLabel.Font = New-Object Drawing.Font("Arial",14,[Drawing.FontStyle]::Bold)
$form.Controls.Add($moneyLabel)

# Score
$scoreLabel = New-Object Windows.Forms.Label
$scoreLabel.Location = New-Object Drawing.Point(300,75)
$scoreLabel.Size = New-Object Drawing.Size(250,30)
$scoreLabel.Font = New-Object Drawing.Font("Arial",14,[Drawing.FontStyle]::Bold)
$form.Controls.Add($scoreLabel)

# Level
$levelLabel = New-Object Windows.Forms.Label
$levelLabel.Location = New-Object Drawing.Point(600,75)
$levelLabel.Size = New-Object Drawing.Size(200,30)
$levelLabel.Font = New-Object Drawing.Font("Arial",14,[Drawing.FontStyle]::Bold)
$form.Controls.Add($levelLabel)

function Update-Stats {
    $moneyLabel.Text = "💰 Money: $($script:Money) EUR"
    $scoreLabel.Text = "⭐ Score: $($script:Score)"
    $levelLabel.Text = "Level: $($script:Level)"
}

# Customer area
$customerBox = New-Object Windows.Forms.GroupBox
$customerBox.Text = "CUSTOMER ORDER"
$customerBox.Location = New-Object Drawing.Point(25,125)
$customerBox.Size = New-Object Drawing.Size(370,130)
$customerBox.Font = New-Object Drawing.Font("Arial",11,[Drawing.FontStyle]::Bold)
$form.Controls.Add($customerBox)

$orderLabel = New-Object Windows.Forms.Label
$orderLabel.Text = "Welcome! Press NEW ORDER."
$orderLabel.Location = New-Object Drawing.Point(15,35)
$orderLabel.Size = New-Object Drawing.Size(335,65)
$orderLabel.Font = New-Object Drawing.Font("Arial",13)
$customerBox.Controls.Add($orderLabel)

# Kitchen
$kitchen = New-Object Windows.Forms.GroupBox
$kitchen.Text = "YOUR GREEK KITCHEN"
$kitchen.Location = New-Object Drawing.Point(420,125)
$kitchen.Size = New-Object Drawing.Size(390,330)
$kitchen.Font = New-Object Drawing.Font("Arial",11,[Drawing.FontStyle]::Bold)
$form.Controls.Add($kitchen)

$ingredients = @(
    "Pita Bread",
    "Pork Gyros",
    "Chicken Gyros",
    "Doner Kebab",
    "Tomato",
    "Onion",
    "Tzatziki",
    "French Fries",
    "Mustard",
    "Ketchup"
)

$checkedIngredients = New-Object System.Collections.ArrayList

for ($i=0; $i -lt $ingredients.Count; $i++) {
    $cb = New-Object Windows.Forms.CheckBox
    $cb.Text = $ingredients[$i]
    $cb.Location = New-Object Drawing.Point(
        20 + ([math]::Floor($i / 5) * 175),
        45 + (($i % 5) * 42)
    )
    $cb.Size = New-Object Drawing.Size(165,30)
    $cb.Font = New-Object Drawing.Font("Arial",10)
    $kitchen.Controls.Add($cb)
    [void]$checkedIngredients.Add($cb)
}

# Food preview
$preview = New-Object Windows.Forms.Label
$preview.Text = "🌯 YOUR SOUVLAKI 🌯"
$preview.Location = New-Object Drawing.Point(30,280)
$preview.Size = New-Object Drawing.Size(330,40)
$preview.Font = New-Object Drawing.Font("Arial",16,[Drawing.FontStyle]::Bold)
$preview.ForeColor = [Drawing.Color]::DarkGreen
$kitchen.Controls.Add($preview)

# Log
$log = New-Object Windows.Forms.ListBox
$log.Location = New-Object Drawing.Point(25,275)
$log.Size = New-Object Drawing.Size(370,180)
$log.Font = New-Object Drawing.Font("Arial",10)
$form.Controls.Add($log)

function New-Order {
    $types = @(
        "Pork Gyros Pita",
        "Chicken Gyros Pita",
        "Doner Kebab Pita",
        "Greek Souvlaki"
    )

    $script:Order = Get-Random -InputObject $types
    $orderLabel.Text = "Customer wants:`r`n$($script:Order)"
    foreach ($cb in $checkedIngredients) {
        $cb.Checked = $false
    }
    $preview.Text = "🌯 PREPARE THE ORDER!"
    $log.Items.Add("New customer: $($script:Order)")
}

function Serve-Order {
    if (!$script:Order) {
        [Windows.Forms.MessageBox]::Show("Create a new order first!")
        return
    }

    $selected = @(
        $checkedIngredients |
        Where-Object { $_.Checked } |
        ForEach-Object { $_.Text }
    )

    $correct = $false

    switch ($script:Order) {
        "Pork Gyros Pita" {
            $correct = (
                $selected -contains "Pita Bread" -and
                $selected -contains "Pork Gyros"
            )
        }
        "Chicken Gyros Pita" {
            $correct = (
                $selected -contains "Pita Bread" -and
                $selected -contains "Chicken Gyros"
            )
        }
        "Doner Kebab Pita" {
            $correct = (
                $selected -contains "Pita Bread" -and
                $selected -contains "Doner Kebab"
            )
        }
        "Greek Souvlaki" {
            $correct = (
                $selected -contains "Pita Bread" -and
                $selected -contains "Pork Gyros"
            )
        }
    }

    if ($correct) {
        $bonus = 5 + ($script:Level * 2)
        $script:Money += $bonus
        $script:Score += 10
        $script:OrderCount++

        if ($script:OrderCount % 5 -eq 0) {
            $script:Level++
        }

        $log.Items.Add("SUCCESS! Customer paid $bonus EUR.")
        $preview.Text = "✅ ORDER SERVED!"
        [Windows.Forms.MessageBox]::Show(
            "Excellent! You earned $bonus EUR!",
            "Order completed"
        )
        $script:Order = $null
        $orderLabel.Text = "Order completed! Next customer!"
    }
    else {
        $script:Money = [math]::Max(0,$script:Money - 2)
        $log.Items.Add("Wrong order! -2 EUR")
        [Windows.Forms.MessageBox]::Show(
            "Wrong ingredients! Try again."
        )
    }

    Update-Stats
}

# Buttons
$newButton = New-Object Windows.Forms.Button
$newButton.Text = "NEW ORDER"
$newButton.Location = New-Object Drawing.Point(40,485)
$newButton.Size = New-Object Drawing.Size(170,55)
$newButton.BackColor = [Drawing.Color]::LightBlue
$newButton.Font = New-Object Drawing.Font("Arial",12,[Drawing.FontStyle]::Bold)
$newButton.Add_Click({ New-Order })
$form.Controls.Add($newButton)

$serveButton = New-Object Windows.Forms.Button
$serveButton.Text = "SERVE FOOD"
$serveButton.Location = New-Object Drawing.Point(240,485)
$serveButton.Size = New-Object Drawing.Size(170,55)
$serveButton.BackColor = [Drawing.Color]::LightGreen
$serveButton.Font = New-Object Drawing.Font("Arial",12,[Drawing.FontStyle]::Bold)
$serveButton.Add_Click({ Serve-Order })
$form.Controls.Add($serveButton)

$resetButton = New-Object Windows.Forms.Button
$resetButton.Text = "NEW GAME"
$resetButton.Location = New-Object Drawing.Point(440,485)
$resetButton.Size = New-Object Drawing.Size(150,55)
$resetButton.BackColor = [Drawing.Color]::LightSalmon
$resetButton.Font = New-Object Drawing.Font("Arial",12,[Drawing.FontStyle]::Bold)

$resetButton.Add_Click({
    $script:Money = 20
    $script:Score = 0
    $script:Level = 1
    $script:OrderCount = 0
    $script:Order = $null
    $log.Items.Clear()
    $orderLabel.Text = "Welcome! Press NEW ORDER."
    $preview.Text = "🌯 YOUR SOUVLAKI 🌯"
    foreach ($cb in $checkedIngredients) {
        $cb.Checked = $false
    }
    Update-Stats
})

$form.Controls.Add($resetButton)

# Exit
$exitButton = New-Object Windows.Forms.Button
$exitButton.Text = "EXIT"
$exitButton.Location = New-Object Drawing.Point(630,485)
$exitButton.Size = New-Object Drawing.Size(150,55)
$exitButton.BackColor = [Drawing.Color]::Salmon
$exitButton.Add_Click({ $form.Close() })
$form.Controls.Add($exitButton)

Update-Stats
[void]$form.ShowDialog()
