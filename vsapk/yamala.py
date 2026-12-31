#!/usr/bin/env python3
"""V-Slice kaynak koduna editör değişikliklerini uygular. Kullanım: yamala.py <funkin klasörü>"""
import os,re,shutil,sys
root=sys.argv[1]; here=os.path.dirname(os.path.abspath(__file__))
def edit(path,*pairs):
    p=os.path.join(root,path); s=open(p,encoding='utf-8').read()
    for old,new in pairs:
        if new in s: continue
        if old not in s: sys.exit(f'{path}: bulunamadı:\n{old}')
        s=s.replace(old,new,1)
    open(p,'w',encoding='utf-8').write(s)
def put(src,dst):
    d=os.path.join(root,dst); os.makedirs(os.path.dirname(d),exist_ok=True); shutil.copy(os.path.join(here,'ek',src),d)

put('EditorTouchOverlay.hx','source/funkin/mobile/editor/EditorTouchOverlay.hx')
put('EditorFiles.hx','source/funkin/mobile/editor/EditorFiles.hx')
put('EditorImages.hx','source/funkin/mobile/editor/EditorImages.hx')
put('EditorFileExtension.java','source/funkin/external/android/java/funkin/extension/EditorFileExtension.java')

# resmî oyunun yanına ayrı uygulama olarak kurulsun
edit('project.hxp',
 ('static final PACKAGE_NAME:String = "me.funkin.fnf";','static final PACKAGE_NAME:String = "me.funkin.fnf.editor";'),
 ('static final TITLE_MOBILE:String = "FNF";','static final TITLE_MOBILE:String = "FNF Editor";'),
 ('    "funkin.extensions.AudioSession"\n','    "funkin.extensions.AudioSession",\n    "funkin.extensions.EditorFileExtension"\n'))

edit('source/funkin/InitState.hx',
 ('      SongEventHelper.generateEaseGraphsBitmaps();\n','      SongEventHelper.generateEaseGraphsBitmaps();\n\n      #if FEATURE_CHART_EDITOR\n      // On-screen keys and touch gestures for the debug editors.\n      funkin.mobile.editor.EditorTouchOverlay.init();\n      #end\n'))

edit('source/funkin/external/android/CallbackUtil.hx',
 ('  public static var onFNFCOpen:FlxTypedSignal<String->Void> = new FlxTypedSignal<String->Void>();\n',
  '  public static var onFNFCOpen:FlxTypedSignal<String->Void> = new FlxTypedSignal<String->Void>();\n\n  /**\n   * Signal triggered when a file was chosen for one of the editors. The path is empty when it was cancelled.\n   */\n  public static var onEditorFile:FlxTypedSignal<String->Void> = new FlxTypedSignal<String->Void>();\n'))

E='funkin.mobile.editor.EditorFiles'
fail='''    #elseif android
    trace('Choosing a folder is not possible on Android');
    funkin.mobile.editor.EditorTouchOverlay.message('Choosing a folder is not possible on Android');
    if (onCancel != null) onCancel();
    #else
    FileDialog.openDirectory('''
edit('source/funkin/util/FileUtil.hx',
 ('    #else\n    FileDialog.openDirectory(',fail),
 ('''    #else
    FileDialog.openFile(Lib.current.stage.window, dialogTitle, function(filepaths:Array<String>, filter):Void
    {
      if (filepaths.length > 0)
      {
        if (onSelect != null)
        {
          onSelect(SelectedFileData.fromPath(''',f'''    #elseif android
    {E}.pick(function(path:String) onSelect(SelectedFileData.fromPath(path)), onCancel);
    #else
    FileDialog.openFile(Lib.current.stage.window, dialogTitle, function(filepaths:Array<String>, filter):Void
    {{
      if (filepaths.length > 0)
      {{
        if (onSelect != null)
        {{
          onSelect(SelectedFileData.fromPath('''),
 ('''    #else
    FileDialog.openFile(Lib.current.stage.window, dialogTitle, function(filepaths:Array<String>, filter):Void
    {
      if (filepaths.length > 0)
      {
        if (onSelect != null)
        {
          onSelect(filepaths);''',f'''    #elseif android
    {E}.pick(function(path:String) onSelect([path]), onCancel);
    #else
    FileDialog.openFile(Lib.current.stage.window, dialogTitle, function(filepaths:Array<String>, filter):Void
    {{
      if (filepaths.length > 0)
      {{
        if (onSelect != null)
        {{
          onSelect(filepaths);'''),
 ('''    #else
    FileDialog.saveFile(Lib.current.stage.window, dialogTitle, function(filepath:String, filter):Void
    {
      if (filepath != null)
      {
        if (onSelect != null)''',f'''    #elseif android
    if (onSelect != null) onSelect({E}.freePath(defaultPath));
    #else
    FileDialog.saveFile(Lib.current.stage.window, dialogTitle, function(filepath:String, filter):Void
    {{
      if (filepath != null)
      {{
        if (onSelect != null)'''),
 ('''    #else
    FileDialog.saveFile(Lib.current.stage.window, dialogTitle, function(filepath:String, filter):Void
    {
      if (filepath != null)
      {
        if (data != null)''',f'''    #elseif android
    var savedPath:String = {E}.save(defaultPath, data);
    if (onSave != null) onSave(savedPath);
    #else
    FileDialog.saveFile(Lib.current.stage.window, dialogTitle, function(filepath:String, filter):Void
    {{
      if (filepath != null)
      {{
        if (data != null)'''),
 ('''    var file = new FileReference();
    file.addEventListener(Event.SELECT''',f'''    #if android
    {E}.pick(function(path:String)
    {{
      var picked = new FileReference();
      @:privateAccess picked.data = openfl.utils.ByteArray.fromBytes(Bytes.fromFile(path));
      @:privateAccess picked.name = Path.withoutDirectory(path);
      callback(picked);
    }});
    return;
    #end

    var file = new FileReference();
    file.addEventListener(Event.SELECT'''),
 ('''    var file = new FileReference();

    file.addEventListener(Event.COMPLETE''',f'''    #if android
    {E}.save(path, Bytes.ofString(data));
    callback('success');
    return;
    #end

    var file = new FileReference();

    file.addEventListener(Event.COMPLETE'''),
 ("    #if windows\n    Sys.command('explorer', [pathFolder","    #if android\n    funkin.external.android.DataFolderUtil.openDataFolder();\n    #elseif windows\n    Sys.command('explorer', [pathFolder"),
 ("    #if windows\n    Sys.command('explorer', ['/select,'","    #if android\n    funkin.external.android.DataFolderUtil.openDataFolder();\n    #elseif windows\n    Sys.command('explorer', ['/select,'"))

edit('source/funkin/ui/debug/anim/DebugBoundingState.hx',
 ('''    if ((saveString != null) && (saveString.length > 0))
    {
''',f'''    if ((saveString != null) && (saveString.length > 0))
    {{
      #if android
      {E}.save(fileName, haxe.io.Bytes.ofString(saveString));
      return;
      #end
'''))
# mobilde resimler sıkıştırılmış doku olarak paketlenir, sahne editörü PNG ister
I='funkin.mobile.editor.EditorImages'
edit('source/funkin/ui/debug/stageeditor/handlers/StageDataHandler.hx',
 ("var validName:String = objData.assetPath + file.substring(checkFor.length);",f"var validName:String = {I}.name(objData.assetPath + file.substring(checkFor.length));"),
 ("Assets.getBytes('${state.stageFolder}:$file')",f"{I}.bytes('${{state.stageFolder}}:$file')"),
 ("Assets.getBytes(Paths.image(objData.assetPath))",f"{I}.bytes(Paths.image(objData.assetPath))"))
print('Yama tamam')
