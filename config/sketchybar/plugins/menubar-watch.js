// returns once the mouse is below the menu bar and no menu (window layer 101) is open
ObjC.import('AppKit');
ObjC.import('CoreGraphics');

function menuOpen() {
  const windows = ObjC.deepUnwrap(ObjC.castRefToObject($.CGWindowListCopyWindowInfo($.kCGWindowListOptionOnScreenOnly, 0)));
  // NoMachine keeps 1px wide windows on this layer along the screen edges
  return windows.some((w) => w.kCGWindowLayer === 101 && w.kCGWindowBounds.Width > 1 && w.kCGWindowBounds.Height > 1);
}

function run() {
  // mouse coordinates start at the bottom of the main screen
  const height = $.NSScreen.screens.objectAtIndex(0).frame.size.height;
  delay(0.5);
  while (height - $.NSEvent.mouseLocation.y < 32 || menuOpen()) {
    delay(0.25);
  }
}
