#****************************************************************************************************************************************************
# Software...: Empacotador & Desempacotador Intune Win32app
# Instalador.: Definir depois
# Responsável: FABRICIO Viana RIBEIRO
# Data.......: 13/10/2025
# Obs........: Colocar o IntuneWinAppUtil.exe na mesma pasta deste script.
# Obs........: Colocar o IntuneWinAppUtilDecoder.exe na mesma pasta deste script.
#****************************************************************************************************************************************************
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles() 

# Caminho padrão da ferramenta (ajuste conforme necessário)
$directoryPath = (Get-Location).Path
$defaultToolPath = "$directoryPath\IntuneWinAppUtil.exe"

# Criar o formulário
$form = New-Object System.Windows.Forms.Form
$form.Text = "Empacotador IntuneWin"
$form.Size = New-Object System.Drawing.Size(400,180)
$form.StartPosition = "CenterScreen"

# Botão único
$btnSelectSetup = New-Object System.Windows.Forms.Button
$btnSelectSetup.Text = "Selecionar Setup e Gerar Pacote"
$btnSelectSetup.Location = New-Object System.Drawing.Point(80,40)
$btnSelectSetup.Size = New-Object System.Drawing.Size(220,40)
$form.Controls.Add($btnSelectSetup)

# Evento do botão
$btnSelectSetup.Add_Click({
    $fileDialog = New-Object System.Windows.Forms.OpenFileDialog
    $fileDialog.Title = "Selecione o arquivo de instalação"
    $fileDialog.Filter = "Instaladores (*.exe;*.msi;*.msix;*.ps1)|*.exe;*.msi;*.msix;*.ps1|Todos os arquivos (*.*)|*.*"

    if ($fileDialog.ShowDialog($form) -eq "OK") {
        $sourceFile   = $fileDialog.FileName
        $sourceFolder = Split-Path $sourceFile -Parent
        $fileName     = [System.IO.Path]::GetFileName($sourceFile)

        # Verifica ferramenta
        if (-not (Test-Path $defaultToolPath)) {
            [System.Windows.Forms.MessageBox]::Show($form,"Ferramenta IntuneWinAppUtil.exe não encontrada em:`n$defaultToolPath","Erro",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
            return
        }

        # Definir pasta de saída
        $parentFolder = Split-Path $sourceFolder -Parent
        $outputFolder = Join-Path $parentFolder "#IntuneWin"
        if (-not (Test-Path $outputFolder)) {
            New-Item -ItemType Directory -Path $outputFolder | Out-Null
        }

        $outputFile = Join-Path $outputFolder "$fileName.intunewin"

        # Se já existir, pergunta se sobrescreve
        if (Test-Path $outputFile) {
            $overwrite = [System.Windows.Forms.MessageBox]::Show($form,"O arquivo '$fileName.intunewin' já existe. Deseja sobrescrever?","Confirmação",[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Question)
            if ($overwrite -ne "Yes") {
                return
            }
        }

        # Executar ferramenta
        $arguments = "-c `"$sourceFolder`" -s `"$fileName`" -o `"$outputFolder`" -q"
        try {
            Start-Process -FilePath $defaultToolPath -ArgumentList $arguments -Wait
            #Start-Process -WindowStyle hidden -FilePath $defaultToolPath -ArgumentList $arguments -Wait

            # Mensagem de sucesso com opção de abrir a pasta
            $msg = "Pacote gerado com sucesso em:`n$outputFile`n`nDeseja abrir a pasta de saída?"
            $result = [System.Windows.Forms.MessageBox]::Show($form,$msg,"Sucesso",[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Information)

            if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
                # Abre somente a pasta de saída
                Start-Process explorer.exe $outputFolder
            }

        } catch {
            [System.Windows.Forms.MessageBox]::Show($form,"Erro ao gerar pacote.`n$_","Erro",[System.Windows.Forms.MessageBoxButtons]::OK,[System.Windows.Forms.MessageBoxIcon]::Error) | Out-Null
        }
    }
})

$form.Add_Shown({$form.Activate()})
[void]$form.ShowDialog()

