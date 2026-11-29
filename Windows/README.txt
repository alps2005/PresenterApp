Presenter for Windows (beta)
============================

A free, open-source presentation app for church services and live events. This is an early beta: please try it
before using it in a service, and tell us what goes wrong.

Installing it
-------------
1. Double-click the installer you downloaded (Presenter-Windows-...-Setup.exe).
2. Windows may say "Windows protected your PC", because the app isn't signed yet. Click "More info", then
   "Run anyway".
3. Presenter installs for the person signed in, adds itself to the Start menu and the Desktop, and opens.

To move to a new version, close Presenter, run the new installer and click Update. To remove Presenter, use Windows Settings >
Apps > Installed apps. Your project stays on the computer either way.

If it says a file is missing, install the Microsoft Visual C++ Redistributable (x64) from Microsoft's website.

What it does
------------
- Make songs by typing or pasting the words (Show > New Song, Ctrl+N), or import song files: OpenLyrics,
  ProPresenter 7 (.pro), ChordPro, SongSelect (.txt, .usr) and plain text (Show > Import Songs, Ctrl+I).
- Import a PDF (Show > Import PDF, or Import PDF in the Media panel under the slides): it's one item in the media
  library. Click it to open or close it, and click a page to show it on screen, behind the words. PowerPoint,
  Keynote and Google Slides decks come in this way after saving them as a PDF.
- Scripture (Show > Scripture, Ctrl+B): import a Bible (Zefania, OSIS, USFX or USX), type a reference such as
  Juan 3:16-18 or search for words, and add the passage to the show, with a second Bible below if you like.
- Build the order of service, and keep several services ("shows").
- Run it live: click a slide, or use the arrow keys and Space. F1 clears everything, F2 the words, F3 the
  background, F4 blacks out the screen and F5 brings it back. V, C, B and the other section keys jump to a song's
  verse, chorus, bridge and so on.
- The audience output opens full screen on a second display (or projector). With one screen, it opens in a window
  so you can try things out (F11 shows or hides it).
- Open a project exported from Presenter on a Mac (File > Open Project File), with its pictures, and export yours
  to take to another computer.
- Settings (File > Settings, Ctrl+,): dark or light, text size, English or Spanish (Español), and the colours for
  LIVE and each kind of song section.

Not in this beta yet: playing videos and audio, editing slide styles, themes, stage display, timers and
messages. Slides made on a Mac with those still show their words and pictures.

Your project
------------
Everything is saved as you go, in %LOCALAPPDATA%\Presenter (File > Open the Project Folder). Each time the app
opens, it keeps a backup there, in Backups. Uninstalling Presenter leaves this folder alone; delete it yourself if
you want your project gone too.

Problems and ideas
------------------
https://github.com/alps2005/PresenterApp/issues
If the app runs into trouble, it writes what happened in %LOCALAPPDATA%\Presenter\Logs (Help > Open the Problem
Logs Folder). Attach that file to your report.

Presenter is free software under the GNU General Public License, version 3 (see LICENSE.txt).
