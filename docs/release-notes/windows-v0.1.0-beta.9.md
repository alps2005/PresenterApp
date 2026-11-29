The ninth beta of **Presenter for Windows** brings **PDFs** and a **Media panel**: a sermon deck or announcements saved as a PDF go into the media library as one item, and a click shows a page on screen.

This is still an early beta. Please try it at a rehearsal before using it in a service, and [tell us](https://github.com/alps2005/PresenterApp/issues) what goes wrong or what you miss.

## Install

1. Download **Presenter-Windows-0.1.0-beta.9-Setup.exe** below.
2. The app isn't code-signed yet, so Microsoft Edge may say the file **"isn't commonly downloaded"** and hold on to it. In Edge's Downloads list, point at the file, click **…** (More actions) and then **Keep**. Edge then asks you to make sure you trust the file: click the arrow next to **Delete** and choose **Keep anyway**.
3. Double-click the file. If Windows says **"Windows protected your PC"**, click **More info**, then **Run anyway**.
4. Presenter installs for the person signed in, adds itself to the Start menu and the Desktop, and opens.

Needs Windows 10 (version 1809 or later) or Windows 11, 64-bit. Nothing else to install: the app carries what it needs.

If Defender or your browser still blocks the download, please [tell us](https://github.com/alps2005/PresenterApp/issues) rather than turning Defender off.

**Coming from beta 2 to 8?** Close Presenter and run the installer. It says Presenter is already installed: click **Update**.

**Coming from beta 1?** Close it and run the installer. You can then delete the old unzipped folder.

Your project carries over either way, because it's kept separately in `%LOCALAPPDATA%\Presenter`.

There are no automatic updates in the beta. To remove Presenter, use **Windows Settings › Apps › Installed apps**. Your project stays on the computer; delete that folder yourself if you want it gone too.

## New in beta 9: PDFs in the media library

- **The Media panel**, under the slides, lists the project's PDFs and pictures, as the Mac's media bin does, with the pictures and videos of a project made on a Mac (videos don't play yet).
- **Import a PDF** with **Show › Import PDF…** or the panel's **Import PDF…** button. PowerPoint, Keynote and Google Slides decks come in this way after saving or downloading them as a PDF. Pages are drawn with the PDF reader built into Windows, in the background: the status bar counts them, and the show can carry on live meanwhile.
- **A PDF is one item**, showing its first page and how many pages it has. **Click it to open it** and its pages appear beside it; click it again to close it. A PDF you've just imported opens on its own.
- **Click a page** to show it on the audience output, whole, behind the words; the words on screen stay. The page on screen, and its PDF, are framed in LIVE's colour. **Clear Background** (F3) takes it off.
- **Right-click** a PDF to open or close it, show its first page, or **Delete PDF…**. **Edit › Undo** brings a deleted PDF back.
- A damaged or password-protected PDF is turned down with a message, and nothing is added.
- PDFs travel with the project (**File › Export Project…**). Presenter for Mac 1.6.2 lists their pages as separate pictures; the next Mac update keeps each PDF together, as here.

## New in betas 7 and 8: Scripture (Show › Scripture…, Ctrl+B)

- **Import a Bible** in Zefania, OSIS, USFX or USX format, such as the Reina-Valera 1909, the King James Version or the World English Bible. Whole translations over 10 MB import since beta 8.
- **Type a reference** such as *Juan 3:16-18* or *John 3:16*, or **search for words**, and add the passage to the show, with a **second Bible** below if you like.

## Not in this beta yet

Videos and audio don't play (a slide with a video background shows black behind its words), and there's no slide editor, themes to edit, stage display, timers, messages or update checks yet. Pictures in HEIC format don't show. Scripture over the cued slide (the Mac's Live panel › Scripture…) isn't here yet either. These come in later betas.

## Reporting a problem

Use [GitHub Issues](https://github.com/alps2005/PresenterApp/issues) and say what you did and what happened. If something went wrong inside the app, it wrote a file in `%LOCALAPPDATA%\Presenter\Logs` (**Help › Open the Problem Logs Folder**): please attach it.
