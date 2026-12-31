package funkin.extensions;

import android.app.Activity;
import android.content.Intent;
import android.database.Cursor;
import android.net.Uri;
import android.provider.OpenableColumns;
import android.util.Log;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;

import org.haxe.extension.Extension;

/** Lets the editors open files with Android's own file picker. */
public class EditorFileExtension extends Extension
{
  private static final int PICK = 0x0E01;

  private static String folder = null;

  public static void pick(final String targetFolder)
  {
    folder = targetFolder;
    Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
    intent.addCategory(Intent.CATEGORY_OPENABLE);
    intent.setType("*/*");
    try
    {
      mainActivity.startActivityForResult(intent, PICK);
    }
    catch (Throwable t)
    {
      Log.e("EditorFiles", "No file picker: " + t.getMessage());
      CallbackUtil.callMethod("onEditorFile", "");
    }
  }

  @Override
  public boolean onActivityResult(int requestCode, int resultCode, Intent data)
  {
    if (requestCode != PICK) return true;
    String result = "";
    if (resultCode == Activity.RESULT_OK && data != null && data.getData() != null)
    {
      try
      {
        result = copy(data.getData());
      }
      catch (Throwable t)
      {
        Log.e("EditorFiles", "Could not copy the file: " + t.getMessage());
      }
    }
    CallbackUtil.callMethod("onEditorFile", result);
    return true;
  }

  private static String copy(Uri uri) throws Exception
  {
    String name = null;
    Cursor cursor = mainContext.getContentResolver().query(uri, null, null, null, null);
    if (cursor != null)
    {
      try
      {
        int column = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME);
        if (column >= 0 && cursor.moveToFirst()) name = cursor.getString(column);
      }
      finally
      {
        cursor.close();
      }
    }
    if (name == null || name.length() == 0) name = "file";
    name = new File(name).getName();

    int dot = name.lastIndexOf('.');
    String start = dot > 0 ? name.substring(0, dot) : name;
    String ending = dot > 0 ? name.substring(dot) : "";
    File target = new File(folder, name);
    for (int number = 2; target.exists(); number++) target = new File(folder, start + " (" + number + ")" + ending);

    InputStream in = mainContext.getContentResolver().openInputStream(uri);
    if (in == null) throw new Exception("empty");
    try
    {
      OutputStream out = new FileOutputStream(target);
      try
      {
        byte[] buffer = new byte[65536];
        int count;
        while ((count = in.read(buffer)) > 0) out.write(buffer, 0, count);
      }
      finally
      {
        out.close();
      }
    }
    finally
    {
      in.close();
    }
    return target.getAbsolutePath();
  }
}
