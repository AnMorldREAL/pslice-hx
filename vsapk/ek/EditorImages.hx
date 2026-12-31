package funkin.mobile.editor;

#if FEATURE_STAGE_EDITOR
import haxe.io.Bytes;
import haxe.io.Path;
import lime.graphics.Image;
import lime.graphics.ImageBuffer;
import lime.utils.UInt8Array;
import openfl.Lib;
import openfl.display.BitmapData;

/**
 * The mobile game ships most pictures as compressed textures that only the graphics chip can read,
 * but the stage editor works with PNG files. This draws such a texture once and turns the result into a PNG.
 */
@:access(openfl.display3D.Context3D)
class EditorImages
{
  public static function bytes(path:String):Bytes
  {
    var ending = Path.extension(path);
    var plain = ending != 'astc' && (ending != 'png' || lime.utils.Assets.exists(path, BINARY));
    var source:Null<BitmapData> = plain ? null : openfl.utils.Assets.getBitmapData(path, false);
    if (source == null) return openfl.utils.Assets.getBytes(path);

    var result = readable(source) ? source.image.encode(PNG) : encode(source);
    source.dispose();
    return result;
  }

  /** A file name for the editor: a compressed texture counts as a PNG. **/
  public static function name(path:String):String
  {
    return Path.extension(path) == 'astc' ? Path.withExtension(path, 'png') : path;
  }

  static function readable(bitmap:BitmapData):Bool
  {
    return bitmap.readable && bitmap.image != null;
  }

  static function encode(source:BitmapData):Bytes
  {
    var context = Lib.current.stage.context3D;
    var width = source.width;
    var height = source.height;
    var texture = context.createRectangleTexture(width, height, BGRA, true);
    var target = BitmapData.fromTexture(texture);

    var oldTarget = context.__state.renderToTexture;
    var oldDepth = context.__state.renderToTextureDepthStencil;
    var oldAntiAlias = context.__state.renderToTextureAntiAlias;
    var oldSurface = context.__state.renderToTextureSurfaceSelector;

    context.setRenderToTexture(texture, true);
    context.clear(0, 0, 0, 0, 1, 0);
    target.draw(source);

    context.setRenderToTexture(texture, true);
    context.__flushGLFramebuffer();
    var data = new UInt8Array(width * height * 4);
    context.gl.readPixels(0, 0, width, height, context.gl.RGBA, context.gl.UNSIGNED_BYTE, data);

    if (oldTarget != null) context.setRenderToTexture(oldTarget, oldDepth, oldAntiAlias, oldSurface);
    else context.setRenderToBackBuffer();
    target.dispose();
    texture.dispose();

    // the colors in these textures are not multiplied with their transparency, a PNG wants them the same way
    return new Image(new ImageBuffer(data, width, height, 32, RGBA32)).encode(PNG);
  }
}
#end
