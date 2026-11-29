using global::Windows.Data.Pdf;
using global::Windows.Storage.Streams;

namespace Presenter.Windows.Core;

/// <summary>Why a PDF's pages couldn't be made into pictures. The app says it in the operator's language.</summary>
public enum PdfFailure
{
    /// <summary>Not a PDF, damaged, or password-protected.</summary>
    Unreadable,
    NoPages,
    WriteFailed,
}

public sealed class PdfPagesException(PdfFailure failure, Exception? inner = null)
    : Exception($"The PDF's pages couldn't be made into pictures ({failure}).", inner)
{
    public PdfFailure Failure { get; } = failure;
}

/// <summary>
/// Renders a PDF's pages as pictures for slides (a sermon deck exported from PowerPoint, Keynote or Google Slides),
/// with the PDF reader built into Windows (Windows.Data.Pdf), as the Mac app does with PDFKit (Presenter/Media/PDFPages.swift).
/// The engine's addPictures command then makes them a presentation.
/// </summary>
/// <remarks>Doesn't touch the engine, so it can run off the UI thread.</remarks>
public static class PdfPages
{
    /// <summary>The long side of each page's picture, in pixels: the Mac app's MediaLibrary.maxPixelSize.</summary>
    public const int MaxPixels = 3840;

    /// <summary>
    /// Writes each page of <paramref name="pdfPath"/> as a PNG into <paramref name="folder"/>, at most
    /// <paramref name="maxPixels"/> on its long side, on white like paper, and returns the files in page order.
    /// <paramref name="progress"/> gets the number of pages done and the total. Throws <see cref="PdfPagesException"/>.
    /// </summary>
    public static async Task<IReadOnlyList<string>> RenderAsync(string pdfPath, string folder, int maxPixels = MaxPixels,
        IProgress<(int Done, int Total)>? progress = null)
    {
        // Open for as long as the document is read: Windows reads the pages from it as they're rendered.
        await using var file = OpenRead(pdfPath);
        PdfDocument document;
        try
        {
            // A password-protected PDF throws here, as a damaged one does.
            document = await PdfDocument.LoadFromStreamAsync(file.AsRandomAccessStream());
        }
        catch (Exception error)
        {
            throw new PdfPagesException(PdfFailure.Unreadable, error);
        }
        var count = (int)document.PageCount;
        if (count == 0) throw new PdfPagesException(PdfFailure.NoPages);

        try
        {
            Directory.CreateDirectory(folder);
        }
        catch (Exception error) when (error is IOException or UnauthorizedAccessException)
        {
            throw new PdfPagesException(PdfFailure.WriteFailed, error);
        }
        var name = Path.GetFileNameWithoutExtension(pdfPath);
        var files = new List<string>();
        for (var index = 0; index < count; index++)
        {
            using var page = document.GetPage((uint)index);
            // The size as shown: the crop box, turned if the page is turned. In 1/96 inch, but only the shape matters.
            var size = page.Size;
            if (size.Width <= 0 || size.Height <= 0) continue;
            var scale = maxPixels / Math.Max(size.Width, size.Height);
            var options = new PdfPageRenderOptions
            {
                // PNG on white are the defaults.
                DestinationWidth = (uint)Math.Max(1, Math.Round(size.Width * scale)),
                DestinationHeight = (uint)Math.Max(1, Math.Round(size.Height * scale)),
            };
            var output = Path.Combine(folder, $"{name} page {index + 1}.png");
            try
            {
                using var picture = new InMemoryRandomAccessStream();
                await page.RenderToStreamAsync(picture, options);
                picture.Seek(0);
                await using var stream = File.Create(output);
                await picture.AsStreamForRead().CopyToAsync(stream);
            }
            catch (Exception error)
            {
                throw new PdfPagesException(PdfFailure.WriteFailed, error);
            }
            files.Add(output);
            progress?.Report((index + 1, count));
        }
        if (files.Count == 0) throw new PdfPagesException(PdfFailure.NoPages);
        return files;
    }

    private static FileStream OpenRead(string path)
    {
        try
        {
            return File.OpenRead(path);
        }
        catch (Exception error) when (error is IOException or UnauthorizedAccessException)
        {
            throw new PdfPagesException(PdfFailure.Unreadable, error);
        }
    }
}
