// Desktop shell: starts the game's own server on this computer and shows it in a window.
const { app, BrowserWindow } = require('electron');
const path = require('node:path'), { pathToFileURL } = require('node:url');

// A fixed port: saves belong to the address, so changing it would hide them.
const PORT = '47813';
if (!app.requestSingleInstanceLock()) app.quit();
else app.whenReady().then(async () => {
  // serve.mjs reads its options from argv[2] on; a packaged app has no script name there.
  process.argv = [process.execPath, 'serve.mjs', PORT, ...process.argv.filter((a) => a === '--lan')];
  await import(pathToFileURL(path.join(__dirname, 'game', 'serve.mjs')));
  const win = new BrowserWindow({ width: 1280, height: 800, autoHideMenuBar: true, backgroundColor: '#000000' });
  app.on('second-instance', () => { win.restore(); win.focus(); });
  win.loadURL(`http://localhost:${PORT}/`);
});
app.on('window-all-closed', () => app.quit());
