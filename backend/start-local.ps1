param(
    [string]$DatabaseUser = 'root',
    [string]$DatabaseHost = '127.0.0.1',
    [int]$DatabasePort = 3306
)

$ErrorActionPreference = 'Stop'
$backendDirectory = $PSScriptRoot
$previousJavaHome = $env:JAVA_HOME
$previousPath = $env:Path

# 优先使用已安装的工具。找不到时使用本项目验证过的临时工具。
$javaHomes = @()
if ($env:JAVA_HOME) { $javaHomes += $env:JAVA_HOME }
$javaCommand = Get-Command java.exe -ErrorAction SilentlyContinue
if ($javaCommand) { $javaHomes += Split-Path (Split-Path $javaCommand.Source -Parent) -Parent }
$toolDirectory = Join-Path $env:TEMP 'learnfrombug-test-tools'
$jdkDirectory = Join-Path $toolDirectory 'jdk'
if (Test-Path $jdkDirectory) {
    $javaHomes += @(Get-ChildItem $jdkDirectory -Directory -Filter 'jdk-25*' | Select-Object -ExpandProperty FullName)
}
$javaHome = $null
foreach ($candidate in $javaHomes) {
    $executable = Join-Path $candidate 'bin/java.exe'
    if ((Test-Path $executable) -and ((& $executable --version | Out-String) -match '(?m)^(?:openjdk|java) 25(?:\.|\s)')) {
        $javaHome = $candidate
        break
    }
}
if (-not $javaHome) { throw '找不到 Java 25。请先安装 JDK 25。' }
$mavenCommand = Get-Command mvn.cmd -ErrorAction SilentlyContinue
$maven = if ($mavenCommand) { $mavenCommand.Source } else {
    Join-Path $toolDirectory 'maven/apache-maven-3.9.11/bin/mvn.cmd'
}
if (-not (Test-Path $maven)) { throw '找不到 Maven。请先安装 Maven。' }
$mavenOptions = @()
$cachedRepository = Join-Path $env:TEMP 'learn-from-bug-maven-01a28211'
if (Test-Path $cachedRepository) { $mavenOptions += "-Dmaven.repo.local=$cachedRepository" }

$driverFile = Join-Path $backendDirectory 'target/local-mysql-driver.jar'
$databaseUrl = "jdbc:mysql://${DatabaseHost}:${DatabasePort}/bug"
$localConfig = Join-Path $backendDirectory 'config/database.local.properties'
$previousUrl = $env:SPRING_DATASOURCE_URL
$previousUser = $env:SPRING_DATASOURCE_USERNAME
$previousPassword = $env:SPRING_DATASOURCE_PASSWORD
$previousFlywayUrl = $env:SPRING_FLYWAY_URL
$previousFlywayUser = $env:SPRING_FLYWAY_USER
$previousFlywayPassword = $env:SPRING_FLYWAY_PASSWORD

try {
    $env:JAVA_HOME = $javaHome
    $env:Path = "$(Join-Path $javaHome 'bin');$previousPath"
    $env:SPRING_DATASOURCE_URL = $databaseUrl
    $env:SPRING_DATASOURCE_USERNAME = $DatabaseUser
    $hasLocalPassword = (Test-Path $localConfig) -and [bool](Get-Content -LiteralPath $localConfig | Where-Object {
        $_ -match '^\s*spring\.datasource\.password\s*[:=]\s*\S'
    })
    if ($hasLocalPassword) {
        Remove-Item Env:SPRING_DATASOURCE_PASSWORD -ErrorAction SilentlyContinue
        Remove-Item Env:SPRING_FLYWAY_PASSWORD -ErrorAction SilentlyContinue
    } else {
        $env:SPRING_DATASOURCE_PASSWORD = [System.Net.NetworkCredential]::new('', (Read-Host '输入 bug 库的 MySQL 密码' -AsSecureString)).Password
        $env:SPRING_FLYWAY_PASSWORD = $env:SPRING_DATASOURCE_PASSWORD
    }
    $env:SPRING_FLYWAY_URL = $databaseUrl
    $env:SPRING_FLYWAY_USER = $DatabaseUser

    # 从应用包提取项目实际使用的 JDBC 驱动。
    & $maven @mavenOptions -f (Join-Path $backendDirectory 'pom.xml') package '-DskipTests' -q
    if ($LASTEXITCODE -ne 0) { throw '后端打包失败。' }
    $appPackages = @(Get-ChildItem (Join-Path $backendDirectory 'target') -Filter '*.jar' -File |
        Where-Object { $_.Name -notlike 'local-mysql-driver.jar' })
    if ($appPackages.Count -ne 1) { throw '无法唯一确定后端应用包。' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($appPackages[0].FullName)
    try {
        $drivers = @($archive.Entries | Where-Object { $_.FullName -like 'BOOT-INF/lib/mysql-connector-j-*.jar' })
        if ($drivers.Count -ne 1) { throw '无法唯一确定 MySQL 驱动。' }
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($drivers[0], $driverFile, $true)
    }
    finally { $archive.Dispose() }
    & java '-Dfile.encoding=UTF-8' --class-path $driverFile (Join-Path $backendDirectory 'CheckDatabase.java') $localConfig
    if ($LASTEXITCODE -ne 0) { throw '数据库检查未通过。未启动后端，也未执行迁移。' }

    # 保留其他服务，选择当前空闲的本地端口。
    $listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
    $serverPort = 8080
    while ($serverPort -le 8090 -and $listeners.Port -contains $serverPort) { $serverPort++ }
    if ($serverPort -gt 8090) { throw '8080 到 8090 端口均被占用。' }
    Write-Host "后端地址 http://127.0.0.1:$serverPort"
    $frontendEnv = Join-Path (Split-Path $backendDirectory -Parent) 'frontend/.env.local'
    $managedMarker = '# Managed by start-local.ps1'
    $proxySetting = "API_PROXY_TARGET=http://127.0.0.1:$serverPort"
    if (-not (Test-Path $frontendEnv)) {
        if ($serverPort -ne 8080) {
            [System.IO.File]::WriteAllText($frontendEnv, "$managedMarker`n$proxySetting`n", [System.Text.UTF8Encoding]::new($false))
            Write-Host '已设置前端本地代理。前端已运行时需重启。'
        }
    } else {
        $frontendSettings = [System.IO.File]::ReadAllText($frontendEnv)
        if ($frontendSettings.StartsWith($managedMarker)) {
            $frontendSettings = $frontendSettings -replace '(?m)^API_PROXY_TARGET=.*$', $proxySetting
            [System.IO.File]::WriteAllText($frontendEnv, $frontendSettings, [System.Text.UTF8Encoding]::new($false))
        } elseif ($frontendSettings -notmatch [regex]::Escape($proxySetting)) {
            Write-Host "如需联调，请确认 frontend/.env.local 中 $proxySetting"
        }
    }

    # 保存启动日志，方便排查失败原因。
    $logFile = Join-Path $backendDirectory 'target/backend-startup.log'
    $arguments = "--server.address=127.0.0.1 --server.port=$serverPort --spring.flyway.enabled=true --spring.datasource.url=$databaseUrl --spring.datasource.hikari.jdbc-url=$databaseUrl --spring.flyway.url=$databaseUrl"
    try {
        $ErrorActionPreference = 'Continue'
        & $maven @mavenOptions -f (Join-Path $backendDirectory 'pom.xml') spring-boot:run "-Dspring-boot.run.arguments=$arguments" 2>&1 | Tee-Object -FilePath $logFile
        $exitCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = 'Stop' }
    if ($exitCode -ne 0) { throw "后端启动失败。日志位于 $logFile" }
}
finally {
    $env:JAVA_HOME = $previousJavaHome
    $env:Path = $previousPath
    $env:SPRING_DATASOURCE_URL = $previousUrl
    $env:SPRING_DATASOURCE_USERNAME = $previousUser
    $env:SPRING_DATASOURCE_PASSWORD = $previousPassword
    $env:SPRING_FLYWAY_URL = $previousFlywayUrl
    $env:SPRING_FLYWAY_USER = $previousFlywayUser
    $env:SPRING_FLYWAY_PASSWORD = $previousFlywayPassword
}
