$data = [Console]::In.ReadToEnd() | ConvertFrom-Json
$path = $data.tool_input.file_path
$text = "$($data.tool_input.content)$($data.tool_input.new_string)"

if ($path -match '\.env$|secrets\.json$') {
    [Console]::Error.WriteLine("Blocked: secrets files are off-limits.")
    exit 2
}
if ($text -match 'sk-[A-Za-z0-9_-]{20,}|Password\s*=|"[^"]*password[^"]*"\s*:\s*"[^"]+"') {
    [Console]::Error.WriteLine("Blocked: content looks like a secret. Use user-secrets.")
    exit 2
}
exit 0