# hexPlanet: serves a project's progress planet folder over http://localhost so it can open in Claude Code's
# browser pane or any browser (they can't load tasks.json from disk). Started from the project's .claude/launch.json
# "hexplanet" entry, which the /hexplanet skill writes (or run it yourself):
#   powershell -NoProfile -ExecutionPolicy Bypass -File <this file> -Root <project>/.claude/hexplanet -Port <port>
#
# The page can also save its task list (new tasks, prompts, removals) with PUT /tasks.json. Only that one file
# can be written, only by this page: the request must carry the X-Hexplanet header (other websites can't send it
# without a CORS preflight, which this server never approves) and come from this server's own origin.
# The previous version is kept as tasks.json.bak.
param(
    [Parameter(Mandatory = $true)][string]$Root,
    [int]$Port = 8765
)
$Root = [System.IO.Path]::GetFullPath($Root)
$origin = "http://localhost:$Port"
$listener = [System.Net.HttpListener]::new()
$listener.Prefixes.Add("$origin/")
$listener.Start()
Write-Host "Planet ready at $origin/ (serving $Root)"
$types = @{ ".html" = "text/html; charset=utf-8"; ".json" = "application/json; charset=utf-8"; ".js" = "text/javascript"; ".css" = "text/css"; ".png" = "image/png" }
$utf8 = [System.Text.UTF8Encoding]::new($false)
while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request
    try {
        $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath.TrimStart("/"))
        if ($path -eq "") { $path = "index.html" }
        if ($req.HttpMethod -eq "PUT" -and $path -eq "tasks.json") {
            $from = $req.Headers["Origin"]
            if ($req.Headers["X-Hexplanet"] -ne "1" -or ($from -and $from -ne $origin)) {
                $ctx.Response.StatusCode = 403
            } elseif ($req.ContentLength64 -gt 2MB) {
                $ctx.Response.StatusCode = 413
            } else {
                $reader = [System.IO.StreamReader]::new($req.InputStream, $utf8)
                $body = $reader.ReadToEnd(); $reader.Close()
                $data = $body | ConvertFrom-Json   # throws on broken JSON, so a bad request can't clobber the file
                if (-not $data.title) { throw "tasks.json needs a title" }
                $file = Join-Path $Root "tasks.json"; $tmp = "$file.tmp"
                [System.IO.File]::WriteAllText($tmp, $body, $utf8)
                if (Test-Path $file) { Copy-Item $file "$file.bak" -Force }
                Move-Item $tmp $file -Force
                $ctx.Response.StatusCode = 204
            }
        } elseif ($req.HttpMethod -ne "GET" -and $req.HttpMethod -ne "HEAD") {
            $ctx.Response.StatusCode = 405
        } else {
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
        }
    } catch {
        $ctx.Response.StatusCode = 500
    }
    $ctx.Response.Close()
}
