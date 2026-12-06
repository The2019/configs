// macOS only: render every page of a PDF to PNG (1000 px wide) and print the page text.
// Usage: osascript -l JavaScript src/render_pdf.js "/abs/path/file.pdf" /abs/out/dir
ObjC.import('Quartz'); ObjC.import('AppKit');
function run(argv){
  var doc=$.PDFDocument.alloc.initWithURL($.NSURL.fileURLWithPath(argv[0]));
  var out=[];
  for(var i=0;i<doc.pageCount;i++){
    var pg=doc.pageAtIndex(i); var b=pg.boundsForBox(0);
    var s=1000/b.size.width;
    var img=pg.thumbnailOfSizeForBox($.NSMakeSize(b.size.width*s,b.size.height*s),0);
    var rep=$.NSBitmapImageRep.imageRepWithData(img.TIFFRepresentation);
    rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG,$()).writeToFileAtomically(argv[1]+'/p'+('0'+(i+1)).slice(-2)+'.png',true);
    out.push('--- '+(i+1)+' '+b.size.width+'x'+b.size.height+'\n'+ObjC.unwrap(pg.string));
  }
  return out.join('\n');
}
