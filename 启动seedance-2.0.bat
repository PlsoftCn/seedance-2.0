@echo off
chcp 65001 >nul
title seedance-2.0 技能启动台
cd /d "%~dp0"

:menu
cls
echo ==================================================
echo   Seedance 2.0 Skill OS  本地启动台  (v6.7.0)
echo ==================================================
echo   源码目录: %~dp0
echo.
echo   [1] 检查环境（Python 版本 / 安装器是否存在）
echo   [2] 打开技能目录
echo   [3] 安装到 Codex（用户级）
echo   [4] 安装到 Claude Code（用户级）
echo   [5] 安装到某个项目（项目级，需输入路径）
echo   [6] 安装到自定义 skills 目录（--dest）
echo   [7] 打开中文快速上手（docs\QUICKSTART.zh.md）
echo   [8] 查看当前版本信息
echo   [9] 从上游拉取更新
echo   [0] 退出
echo.
set /p choice=请输入序号并回车: 

if "%choice%"=="1" ( call :env & goto menu )
if "%choice%"=="2" ( start "" "%~dp0" & goto menu )
if "%choice%"=="3" ( call :codex & goto menu )
if "%choice%"=="4" ( call :claude & goto menu )
if "%choice%"=="5" ( call :project & goto menu )
if "%choice%"=="6" ( call :dest & goto menu )
if "%choice%"=="7" ( start "" "%~dp0docs\QUICKSTART.zh.md" & goto menu )
if "%choice%"=="8" ( call :info & goto menu )
if "%choice%"=="9" ( call :update & goto menu )
if "%choice%"=="0" exit /b
goto menu

:env
cls
echo === Python 版本 ===
python --version 2>&1
echo.
echo 要求: CPython 3.11 - 3.13（安装/校验脚本依赖此范围）
echo.
echo === 安装器 ===
if exist "%~dp0scripts\install_codex_skill.py" (echo 已找到 scripts\install_codex_skill.py) else (echo 警告：未找到安装器，仓库可能不完整)
echo.
echo === 已安装的 skill（若存在） ===
if exist "%USERPROFILE%\.agents\skills\seedance-20\SKILL.md" echo Codex 用户级: %USERPROFILE%\.agents\skills\seedance-20
if exist "%USERPROFILE%\.claude\skills\seedance-20\SKILL.md" echo Claude Code: %USERPROFILE%\.claude\skills\seedance-20
pause
goto :eof

:codex
cls
echo 目标: %USERPROFILE%\.agents\skills\seedance-20
python "%~dp0scripts\install_codex_skill.py" --client codex --scope user
echo.
echo 装完请重启你的客户端，然后在技能列表里选 seedance-20。
pause
goto :eof

:claude
cls
echo 目标: %USERPROFILE%\.claude\skills\seedance-20
python "%~dp0scripts\install_codex_skill.py" --client claude-code --scope user
echo.
echo 装完请重启 Claude Code，然后选 seedance-20。
pause
goto :eof

:project
cls
set /p projpath=请输入已存在的项目绝对路径（例如 D:\myfilm）: 
if not exist "%projpath%" ( echo 路径不存在，已取消。& pause & goto :eof )
python "%~dp0scripts\install_codex_skill.py" --client codex --scope project --project-root "%projpath%"
pause
goto :eof

:dest
cls
echo 提示：安装器拒绝把目标设在仓库内部；请填客户端会扫描的 skills 父目录。
set /p destpath=请输入 skills 父目录绝对路径: 
python "%~dp0scripts\install_codex_skill.py" --dest "%destpath%"
pause
goto :eof

:info
cls
git log -1 --format="最新提交: %%h  %%ad  %%s" --date=iso
git branch --show-current
git remote -v
echo.
echo 技能文件数量:
dir /s /b skills\SKILL.md | find /c /v ""
echo 版本行:
findstr /i /c:"v6.7.0" README.md >nul && echo v6.7.0
pause
goto :eof

:update
cls
echo 正在从上游拉取更新...
git fetch upstream
git merge upstream/main
echo.
echo 完成。离线备份目录不做同步，保持冻结快照。
pause
goto :eof
