$port = 8765
$root = "C:\Users\charl\.gemini\antigravity\scratch\christmas-raptors-glow"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Serving $root at http://localhost:$port/"

$mimeTypes = @{
  ".html" = "text/html; charset=utf-8"
  ".jpg"  = "image/jpeg"
  ".jpeg" = "image/jpeg"
  ".png"  = "image/png"
  ".css"  = "text/css"
  ".js"   = "application/javascript"
  ".mp3"  = "audio/mpeg"
}

while ($listener.IsListening) {
  $context = $listener.GetContext()
  $request = $context.Request
  $response = $context.Response

  $relPath = $request.Url.LocalPath.TrimStart('/')
  if ([string]::IsNullOrEmpty($relPath)) { $relPath = "index.html" }
  $filePath = Join-Path $root $relPath

  if (Test-Path $filePath -PathType Leaf) {
    $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
    $response.ContentType = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { "application/octet-stream" }
    $bytes = [System.IO.File]::ReadAllBytes($filePath)
    $response.ContentLength64 = $bytes.Length
    $response.OutputStream.Write($bytes, 0, $bytes.Length)
  } else {
    $response.StatusCode = 404
    $msg = [System.Text.Encoding]::UTF8.GetBytes("Not Found")
    $response.OutputStream.Write($msg, 0, $msg.Length)
  }
  $response.Close()
}
