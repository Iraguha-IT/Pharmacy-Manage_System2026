@echo off
echo ========================================
echo Fixing Material-UI Installation
echo ========================================

echo 1. Deleting node_modules...
rmdir /s /q node_modules 2>nul
del package-lock.json 2>nul

echo 2. Clearing npm cache...
call npm cache clean --force

echo 3. Installing dependencies...
call npm install

echo 4. Installing Material-UI...
call npm install @mui/material@5.14.0
call npm install @emotion/react@11.11.1
call npm install @emotion/styled@11.11.0
call npm install @mui/icons-material@5.14.0
call npm install @mui/x-data-grid@6.18.0

echo 5. Installing other dependencies...
call npm install @reduxjs/toolkit axios react-redux react-router-dom react-toastify recharts

echo 6. Installing dev dependencies...
call npm install -D @vitejs/plugin-react vite

echo ========================================
echo Fix complete! Run 'npm run dev' to start
echo ========================================
pause