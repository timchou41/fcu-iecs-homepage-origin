$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Drawing

function Save-ResizedJpeg {
    param(
        [Parameter(Mandatory = $true)][string]$SourcePath,
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [Parameter(Mandatory = $true)][int]$TargetWidth,
        [int]$Quality = 78
    )

    if (-not (Test-Path $SourcePath)) {
        Write-Warning "Skip missing source: $SourcePath"
        return
    }

    $dir = Split-Path -Parent $TargetPath
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    $sourceImage = [System.Drawing.Image]::FromFile($SourcePath)
    try {
        if ($sourceImage.Width -le $TargetWidth) {
            Copy-Item -Path $SourcePath -Destination $TargetPath -Force
            return
        }

        $targetHeight = [int][Math]::Round($sourceImage.Height * ($TargetWidth / [double]$sourceImage.Width))
        $bitmap = New-Object System.Drawing.Bitmap($TargetWidth, $targetHeight)
        try {
            $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
            try {
                $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
                $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                $graphics.DrawImage($sourceImage, 0, 0, $TargetWidth, $targetHeight)
            }
            finally {
                $graphics.Dispose()
            }

            $jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
            $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
            $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$Quality)
            $bitmap.Save($TargetPath, $jpegCodec, $encoderParams)
            $encoderParams.Dispose()
        }
        finally {
            $bitmap.Dispose()
        }
    }
    finally {
        $sourceImage.Dispose()
    }
}

$root = Split-Path -Parent $PSScriptRoot

$jobs = @(
    @{ Src = 'media/img/news/banner/912908.jpg.1336x470_q85_box-46%2C38%2C1814%2C662_crop_detail.jpg'; Widths = @(416, 636) },
    @{ Src = 'media/img/news/banner/957454_6FzlON4.jpg.1336x470_q85_box-0%2C31%2C1790%2C662_crop_detail.jpg'; Widths = @(416, 636) },
    @{ Src = 'media/img/news/banner/2026%E5%B9%B4%E7%94%B3%E8%AB%8B%E8%BD%89%E5%85%A5%E8%B3%87%E8%A8%8A%E7%B3%BB%E5%85%AC%E5%91%8A.png.1336x470_q85_box-0%2C0%2C4536%2C1595_crop_detail.jpg'; Widths = @(416, 636) },
    @{ Src = 'media/img/news/banner/IMG_20240519_205715.jpg.1336x470_q85_box-0%2C1447%2C3120%2C2544_crop_detail.jpg'; Widths = @(416, 636) },
    @{ Src = 'media/img/news/banner/messageImage_1768274094987.jpg.1336x470_q85_box-0%2C0%2C787%2C277_crop_detail.jpg'; Widths = @(416, 636) },
    @{ Src = 'media/img/index/video/2.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/2020-11-20_090106.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/Vwba3LrbsgU/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/FmukxCfdeCA/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/BzFmP4KrLqk/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/pJ1b_c3YfiY/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/XsdIFMIfs04/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/Zr2ejasbnAA/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/mfyi8QoMFjI/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/q7UcqyqDWrs/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/oDDY-HMa8ec/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/gjit7Uspg78/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/BkvyogWN_gY/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/081uH9uoFQo/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/gJzEtuOyiP4/0.jpg'; Widths = @(360) },
    @{ Src = 'media/img/index/video/_zZGSaMcWg0/0.jpg'; Widths = @(360) }
)

foreach ($job in $jobs) {
    $srcAbs = Join-Path $root $job.Src
    foreach ($w in $job.Widths) {
        $target = "$srcAbs.w$w.jpg"
        Save-ResizedJpeg -SourcePath $srcAbs -TargetPath $target -TargetWidth $w -Quality 76
        Write-Output "Generated $target"
    }
}

Write-Output 'Done generating responsive images.'
