@echo off
setlocal
cd /d "%~dp0"

echo ========================================
echo  Batch Video Studio - Build Script
echo ========================================

py -3.11 --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python 3.11 not found. Install it first.
    pause
    exit /b 1
)

echo [1/4] Cleaning previous builds...
if exist dist rmdir /s /q dist
if exist build rmdir /s /q build
if exist *.spec del /q *.spec

echo [2/4] Creating virtual environment...
py -3.11 -m venv .venv
call .venv\Scripts\activate.bat

echo [3/4] Installing dependencies...
python -m pip install --upgrade pip wheel setuptools
pip install -r requirements.txt pyinstaller

echo [4/4] Building executable...
pyinstaller --noconfirm --clean --windowed ^
    --name BatchVideoStudio ^
    --onedir ^
    --exclude-module tkinter ^
    --exclude-module matplotlib ^
    --exclude-module PIL ^
    --exclude-module unittest ^
    --exclude-module curses ^
    --exclude-module sqlite3 ^
    --exclude-module ssl ^
    --exclude-module lzma ^
    --exclude-module PyQt5 ^
    --exclude-module PyQt6 ^
    --exclude-module PySide6.QtQml ^
    --exclude-module PySide6.QtQuick ^
    --exclude-module PySide6.QtWebEngine ^
    --exclude-module PySide6.QtWebEngineCore ^
    --exclude-module PySide6.QtMultimedia ^
    --exclude-module PySide6.QtOpenGL ^
    --exclude-module PySide6.QtPrintSupport ^
    --exclude-module PySide6.QtStateMachine ^
    --exclude-module PySide6.QtTest ^
    --exclude-module PySide6.QtXml ^
    --exclude-module cv2.dnn ^
    --exclude-module cv2.gapi ^
    --exclude-module cv2.ml ^
    --hidden-import PySide6 ^
    --hidden-import PySide6.QtCore ^
    --hidden-import PySide6.QtGui ^
    --hidden-import PySide6.QtWidgets ^
    --hidden-import PySide6.QtSvg ^
    --hidden-import PySide6.QtNetwork ^
    --hidden-import cv2 ^
    --hidden-import cv2.cuda ^
    --hidden-import numpy ^
    --collect-subdir PySide6.QtCore ^
    --collect-subdir PySide6.QtGui ^
    --collect-subdir PySide6.QtWidgets ^
    --collect-subdir PySide6.QtSvg ^
    --collect-subdir PySide6.QtNetwork ^
    --collect-subdir cv2 ^
    --collect-data imageio_ffmpeg ^
    main.py

if errorlevel 1 goto failed

echo.
echo Copying FFmpeg binary...
if not exist "dist\BatchVideoStudio\ffmpeg" mkdir "dist\BatchVideoStudio\ffmpeg"
for /f "delims=" %%i in ('python -c "import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())"') do (
    copy "%%i" "dist\BatchVideoStudio\ffmpeg\ffmpeg.exe" >nul
)

echo.
echo ========================================
echo  Build complete!
echo  Output: dist\BatchVideoStudio\
echo ========================================
dir /b "dist\BatchVideoStudio\" | findstr /v /i "PySide6\|opencv\|ffmpeg\|libssl\|libcrypto\|libpng\|libjpeg\|libwebp\|libtiff\|libfreetype\|libharfbuzz\|libbrotli\|libzstd\|liblzma\|libicu"
echo  ... plus Qt support libraries
echo.
pause
exit /b 0

:failed
echo.
echo Build failed. Review the error above.
pause
exit /b 1
