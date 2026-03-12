function New-RansSimKeys {
    Param([string]$KeyPath)
    
    # Generate RSA Key Pair
    $rsa = [System.Security.Cryptography.RSACryptoServiceProvider]::new(2048)
    $publicKey = $rsa.ToXmlString($false)
    $privateKey = $rsa.ToXmlString($true)
    
    # Save Keys (Benign storage for recovery)
    $publicKey | Out-File (Join-Path $KeyPath "public.xml")
    $privateKey | Out-File (Join-Path $KeyPath "private.xml")
    
    return $rsa
}

function Encrypt-TestFile {
    Param(
        [string]$FilePath,
        [System.Security.Cryptography.RSACryptoServiceProvider]$RsaProvider
    )
    
    try {
        $fileBytes = [System.IO.File]::ReadAllBytes($FilePath)
        
        # 1. Generate AES Key
        $aes = [System.Security.Cryptography.Aes]::Create()
        $aes.KeySize = 256
        $aes.GenerateKey()
        $aes.GenerateIV()
        
        # 2. Encrypt File Content with AES
        $encryptor = $aes.CreateEncryptor()
        $encryptedBytes = $encryptor.TransformFinalBlock($fileBytes, 0, $fileBytes.Length)
        
        # 3. Encrypt AES Key with RSA
        $encryptedAesKey = $RsaProvider.Encrypt($aes.Key, $true)
        
        # 4. Prepare Encrypted File (Header: EncryptedKeyLength (4) + EncryptedKey + IV (16) + EncryptedContent)
        $outputStream = [System.IO.MemoryStream]::new()
        $keyLengthBytes = [System.BitConverter]::GetBytes($encryptedAesKey.Length)
        
        $outputStream.Write($keyLengthBytes, 0, 4)
        $outputStream.Write($encryptedAesKey, 0, $encryptedAesKey.Length)
        $outputStream.Write($aes.IV, 0, 16)
        $outputStream.Write($encryptedBytes, 0, $encryptedBytes.Length)
        
        [System.IO.File]::WriteAllBytes($FilePath + ".ranssim", $outputStream.ToArray())
        Remove-Item $FilePath
        Write-Host "[Crypto] Encrypted: $FilePath" -ForegroundColor Cyan
    } catch {
        Write-Error "[Crypto] Failed to encrypt $FilePath: $_"
    }
}

function Decrypt-TestFile {
    Param(
        [string]$FilePath,
        [string]$PrivateKeyXml
    )
    
    try {
        $rsa = [System.Security.Cryptography.RSACryptoServiceProvider]::new()
        $rsa.FromXmlString($PrivateKeyXml)
        
        $allBytes = [System.IO.File]::ReadAllBytes($FilePath)
        $inputStream = [System.IO.MemoryStream]::new($allBytes)
        
        # Read Key Length
        $keyLengthBuffer = New-Object byte[] 4
        $inputStream.Read($keyLengthBuffer, 0, 4)
        $keyLength = [System.BitConverter]::ToInt32($keyLengthBuffer, 0)
        
        # Read Encrypted AES Key
        $encryptedAesKey = New-Object byte[] $keyLength
        $inputStream.Read($encryptedAesKey, 0, $keyLength)
        
        # Decrypt AES Key
        $aesKey = $rsa.Decrypt($encryptedAesKey, $true)
        
        # Read IV
        $iv = New-Object byte[] 16
        $inputStream.Read($iv, 0, 16)
        
        # Read Encrypted Content
        $encryptedContentSize = $allBytes.Length - 4 - $keyLength - 16
        $encryptedContent = New-Object byte[] $encryptedContentSize
        $inputStream.Read($encryptedContent, 0, $encryptedContentSize)
        
        # Decrypt Content
        $aes = [System.Security.Cryptography.Aes]::Create()
        $aes.Key = $aesKey
        $aes.IV = $iv
        $decryptor = $aes.CreateDecryptor()
        $decryptedBytes = $decryptor.TransformFinalBlock($encryptedContent, 0, $encryptedContent.Length)
        
        $originalPath = $FilePath.Replace(".ranssim", "")
        [System.IO.File]::WriteAllBytes($originalPath, $decryptedBytes)
        Remove-Item $FilePath
        Write-Host "[Crypto] Decrypted: $originalPath" -ForegroundColor Green
    } catch {
        Write-Error "[Crypto] Failed to decrypt $FilePath: $_"
    }
}

Export-ModuleMember -Function New-RansSimKeys, Encrypt-TestFile, Decrypt-TestFile
