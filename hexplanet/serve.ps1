# hexPlanet: serves a project's progress planet folder over http://localhost so it can open in Claude Code's
# browser pane or any browser (they can't load tasks.json from disk). Started from the project's .claude/launch.json
# "hexplanet" entry, which the /hexplanet skill writes (or run it yourself):
#   powershell -NoProfile -ExecutionPolicy Bypass -File <this file> -Root <project>/.claude/hexplanet -Port <port>
param(
    [Parameter(Mandatory = $true)][string]$Root,
    [int]$Port = 8765
)
$Root = [System.IO.Path]::GetFullPath($Root)
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "Planet ready at http://localhost:$Port/ (serving $Root)"
$types = @{ ".html" = "text/html; charset=utf-8"; ".json" = "application/json; charset=utf-8"; ".js" = "text/javascript"; ".css" = "text/css"; ".png" = "image/png" }
while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    try {
        $path = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart("/"))
        if ($path -eq "") { $path = "index.html" }
        $full = [System.IO.Path]::GetFullPath((Join-Path $Root $path))
        if ($full.StartsWith($Root) -and (Test-Path $full -PathType Leaf)) {
            $bytes = [System.IO.File]::ReadAllBytes($full)
            $ext = [System.IO.Path]::GetExtension($full)
            $ctx.Response.ContentType = if ($types.ContainsKey($ext)) { $types[$ext] } else { "application/octet-stream" }
            $ctx.Response.Headers.Add("Cache-Control", "no-store")   # always show the latest task list
            $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $ctx.Response.StatusCode = 404
        }
    } catch {
        $ctx.Response.StatusCode = 500
    }
    $ctx.Response.Close()
}
