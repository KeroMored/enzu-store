@echo off
echo ========================================
echo  KOALA STORE - Fix CORS for Firebase Storage
echo ========================================
echo.
echo This script will configure CORS for your Firebase Storage bucket.
echo.
echo IMPORTANT: You need to have 'gsutil' installed.
echo If you don't have it, follow the guide in IMAGE_FIX_GUIDE.md
echo.
pause
echo.
echo Enter your Firebase Storage bucket name:
echo (Usually: your-project-id.appspot.com)
echo.
set /p BUCKET_NAME="Bucket Name: "
echo.
echo Applying CORS configuration to: gs://%BUCKET_NAME%
echo.
gsutil cors set cors.json gs://%BUCKET_NAME%
echo.
if %ERRORLEVEL% EQU 0 (
    echo ========================================
    echo  SUCCESS! CORS configured successfully.
    echo ========================================
    echo.
    echo Verifying configuration...
    echo.
    gsutil cors get gs://%BUCKET_NAME%
    echo.
    echo ========================================
    echo  NEXT STEPS:
    echo  1. Wait 1-2 minutes for changes to take effect
    echo  2. Clear your browser cache (Ctrl+Shift+Delete)
    echo  3. Refresh your website
    echo  4. Check if images load correctly
    echo ========================================
) else (
    echo ========================================
    echo  ERROR! Failed to apply CORS configuration.
    echo ========================================
    echo.
    echo POSSIBLE CAUSES:
    echo - gsutil is not installed
    echo - Wrong bucket name
    echo - Not authenticated with Google Cloud
    echo.
    echo SOLUTION:
    echo Please follow the manual steps in IMAGE_FIX_GUIDE.md
    echo ========================================
)
echo.
pause
