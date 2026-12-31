package funkin.mobile.editor;

#if android
import funkin.external.android.CallbackUtil;
import funkin.external.android.JNIUtil;
import haxe.io.Bytes;
import haxe.io.Path;
import sys.FileSystem;

/**
 * Opens and saves editor files on Android. Everything ends up in the folder "editor" of the game's own data folder.
 */
class EditorFiles
{
  public static inline var FOLDER:String = 'editor';

  static var waiting:Null<String->Void> = null;
  static var listening:Bool = false;

  /** Shows Android's file picker, copies the chosen file into the editor folder and returns that copy. **/
  public static function pick(onSelect:String->Void, ?onCancel:Void->Void):Void
  {
    if (!listening)
    {
      listening = true;
      CallbackUtil.onEditorFile.add(function(path:String) {
        var next = waiting;
        waiting = null;
        if (next != null) next(path);
      });
    }
    waiting = function(path:String) {
      if (path != null && path != '' && FileSystem.exists(path)) onSelect(path);
      else if (onCancel != null) onCancel();
    };
    makeFolder();
    var open:Null<Dynamic> = JNIUtil.createStaticMethod('funkin/extensions/EditorFileExtension', 'pick', '(Ljava/lang/String;)V');
    if (open != null) open(FileSystem.absolutePath(FOLDER));
  }

  /** Never replaces an older file, the new one gets a number instead. **/
  public static function save(name:Null<String>, data:Bytes):String
  {
    makeFolder();
    var path = freePath(name);
    sys.io.File.saveBytes(path, data);
    EditorTouchOverlay.message('Saved: ' + path);
    return path;
  }

  public static function freePath(name:Null<String>):String
  {
    makeFolder();
    var clean = Path.withoutDirectory(name == null || name == '' ? 'file' : name);
    // some editors suggest names like "Main Stage.*.fnfs", and a few characters are not allowed on phones
    clean = StringTools.replace(clean, '.*.', '.');
    clean = ~/[*?:"<>|]/g.replace(clean, '_');
    var start = Path.withoutExtension(clean);
    var ending = Path.extension(clean) == '' ? '' : '.' + Path.extension(clean);
    var path = '$FOLDER/$clean';
    var number = 2;
    while (FileSystem.exists(path))
    {
      path = '$FOLDER/$start ($number)$ending';
      number++;
    }
    return path;
  }

  static function makeFolder():Void
  {
    if (!FileSystem.exists(FOLDER)) FileSystem.createDirectory(FOLDER);
  }
}
#end
