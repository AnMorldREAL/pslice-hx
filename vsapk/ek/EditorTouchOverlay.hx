package funkin.mobile.editor;

#if FEATURE_CHART_EDITOR
import flixel.FlxG;
import funkin.Paths;
import funkin.ui.debug.anim.DebugBoundingState;
import funkin.ui.debug.charting.ChartEditorState;
import funkin.ui.debug.stageeditor.StageEditorState;
import funkin.ui.mainmenu.MainMenuState;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.KeyboardEvent;
import openfl.events.MouseEvent;
import openfl.events.TouchEvent;
import openfl.geom.Point;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;
import openfl.ui.Keyboard;

/**
 * The debug editors are made for a mouse and a keyboard. This layer sits on top of them and turns touches into both:
 * - on-screen buttons press the real shortcut keys
 * - R-CLICK turns the next tap into a right click
 * - two fingers scroll the chart or move the camera
 * - ZOOM (or a pinch) magnifies the whole screen, because the text is tiny on a phone
 */
class EditorTouchOverlay extends Sprite
{
  public static var instance:Null<EditorTouchOverlay> = null;

  static inline var PRIORITY:Int = 100000;

  /** A tap waits this long before it counts, so that a second finger can still turn it into scrolling. **/
  static inline var TAP_DELAY:Float = 0.07;

  var page:String = 'none';
  var builtFor:String = '';
  var hiddenButtons:Bool = false;
  var menuOpen:Bool = false;

  /** The menus of the editors open on the left, so the keys start on the right. **/
  var onLeft:Bool = false;

  var buttons:Array<TouchButton> = [];
  var held:Null<TouchButton> = null;
  var heldTime:Float = 0;

  /** Modifier keys that stay down until they are tapped again. **/
  var sticky:Map<Int, Bool> = [];

  var rightNext:Bool = false;

  // finger -> mouse
  var passing:Null<Event> = null;
  var queue:Array<Void->Void> = [];
  var pending:Bool = false;
  var pendingTime:Float = 0;
  var pendingX:Float = 0;
  var pendingY:Float = 0;
  var downType:Null<String> = null;

  // two fingers
  var fingers:Map<Int, Point> = [];
  var fingerCount:Int = 0;
  var gesture:Bool = false;
  var middleDown:Bool = false;
  var lastY:Float = 0;
  var lastGap:Float = 0;
  var wheelRest:Float = 0;
  var pinching:Bool = false;
  var gestureMoved:Float = 0;
  var gestureStretched:Float = 0;
  var lastX:Float = 0;

  // magnified screen
  var zoom:Float = 1;
  var baseX:Float = 0;
  var baseY:Float = 0;

  var toast:Null<TextField> = null;
  var toastTime:Float = 0;
  var lastTime:Float = 0;

  public static function init():Void
  {
    if (instance != null) return;
    instance = new EditorTouchOverlay();
    FlxG.stage.addChild(instance);
  }

  public static function message(text:String):Void
  {
    if (instance != null) instance.showToast(text);
  }

  function new()
  {
    super();
    mouseEnabled = false;
    mouseChildren = false;
    lastTime = haxe.Timer.stamp();
    addEventListener(Event.ENTER_FRAME, onFrame);
    for (capture in [true, false])
    {
      FlxG.stage.addEventListener(MouseEvent.MOUSE_DOWN, onMouseDown, capture, PRIORITY);
      FlxG.stage.addEventListener(MouseEvent.MOUSE_MOVE, onMouseMove, capture, PRIORITY);
      FlxG.stage.addEventListener(MouseEvent.MOUSE_UP, onMouseUp, capture, PRIORITY);
      FlxG.stage.addEventListener(TouchEvent.TOUCH_BEGIN, onTouchBegin, capture, PRIORITY);
      FlxG.stage.addEventListener(TouchEvent.TOUCH_MOVE, onTouchMove, capture, PRIORITY);
      FlxG.stage.addEventListener(TouchEvent.TOUCH_END, onTouchEnd, capture, PRIORITY);
    }
  }

  inline function unit():Float
  {
    return FlxG.stage.stageHeight / 720;
  }

  function inEditor():Bool
  {
    return page == 'chart' || page == 'anim' || page == 'stage';
  }

  function findPage():String
  {
    var state = FlxG.state;
    if (state == null || state.subState != null) return 'none';
    if (Std.isOfType(state, ChartEditorState)) return 'chart';
    #if FEATURE_ANIMATION_EDITOR
    if (Std.isOfType(state, DebugBoundingState)) return 'anim';
    #end
    #if FEATURE_STAGE_EDITOR
    if (Std.isOfType(state, StageEditorState)) return 'stage';
    #end
    if (Std.isOfType(state, MainMenuState)) return 'menu';
    return 'none';
  }

  // ------------------------------------------------------------------ magnified screen

  function setZoom(value:Float, x:Float, y:Float):Void
  {
    var game = FlxG.game;
    value = Math.max(1, Math.min(3, value));
    if (zoom == 1)
    {
      baseX = game.x;
      baseY = game.y;
    }
    // the spot under the fingers stays where it is
    var localX = (x - game.x) / zoom;
    var localY = (y - game.y) / zoom;
    zoom = value;
    game.scaleX = value;
    game.scaleY = value;
    moveView(x - localX * value, y - localY * value);
  }

  function moveView(x:Float, y:Float):Void
  {
    if (zoom == 1)
    {
      FlxG.game.x = baseX;
      FlxG.game.y = baseY;
      return;
    }
    // never show the area outside of the game
    FlxG.game.x = Math.min(baseX, Math.max(x, FlxG.stage.stageWidth - (FlxG.stage.stageWidth - baseX) * zoom));
    FlxG.game.y = Math.min(baseY, Math.max(y, FlxG.stage.stageHeight - (FlxG.stage.stageHeight - baseY) * zoom));
  }

  // where a point would be without the magnification
  inline function realX(x:Float):Float
  {
    return zoom == 1 ? x : (x - FlxG.game.x) / zoom + baseX;
  }

  inline function realY(y:Float):Float
  {
    return zoom == 1 ? y : (y - FlxG.game.y) / zoom + baseY;
  }

  // ------------------------------------------------------------------ every frame

  function onFrame(_:Event):Void
  {
    var now = haxe.Timer.stamp();
    var elapsed = Math.min(0.1, now - lastTime);
    lastTime = now;

    var newPage = findPage();
    if (newPage != page)
    {
      leavePage();
      page = newPage;
    }
    var wanted = page + hiddenButtons + menuOpen + onLeft + FlxG.stage.stageWidth + 'x' + FlxG.stage.stageHeight;
    if (wanted != builtFor)
    {
      builtFor = wanted;
      build();
    }

    // stay in front of everything, also after a window resize
    if (parent != null && parent.getChildIndex(this) != parent.numChildren - 1) parent.setChildIndex(this, parent.numChildren - 1);

    if (pending)
    {
      pendingTime += elapsed;
      if (pendingTime >= TAP_DELAY) pressPending();
    }
    if (queue.length > 0)
    {
      var next = queue.shift();
      if (next != null) next();
    }

    if (held != null && held.repeat)
    {
      heldTime += elapsed;
      if (heldTime > 0.4)
      {
        heldTime -= 0.08;
        held.action();
      }
    }

    if (toast != null)
    {
      toastTime -= elapsed;
      if (toastTime <= 0)
      {
        removeChild(toast);
        toast = null;
      }
    }
  }

  function leavePage():Void
  {
    if (zoom != 1) setZoom(1, 0, 0);
    // nothing may stay pressed when the screen changes
    for (key => on in sticky) if (on) sendKey(KeyboardEvent.KEY_UP, key);
    sticky = [];
    if (held != null && held.holdKey != 0) sendKey(KeyboardEvent.KEY_UP, held.holdKey);
    held = null;
    if (downType != null) sendMouse(downType == MouseEvent.RIGHT_MOUSE_DOWN ? MouseEvent.RIGHT_MOUSE_UP : MouseEvent.MOUSE_UP, pendingX, pendingY);
    if (middleDown) sendMouse(MouseEvent.MIDDLE_MOUSE_UP, pendingX, pendingY);
    middleDown = false;
    downType = null;
    pending = false;
    gesture = false;
    rightNext = false;
    menuOpen = false;
    queue = [];
  }

  // ------------------------------------------------------------------ buttons

  function build():Void
  {
    for (button in buttons) removeChild(button);
    buttons = [];
    held = null;

    switch (page)
    {
      case 'menu':
        buildMenu();
      case 'chart':
        column([
          [mod('CTRL', Keyboard.CONTROL), mod('SHIFT', Keyboard.SHIFT)],
          [mod('ALT', Keyboard.ALTERNATE), rightButton()],
          [tap('UNDO', Keyboard.Z, true), tap('REDO', Keyboard.Y, true)],
          [tap('COPY', Keyboard.C, true), tap('PASTE', Keyboard.V, true)],
          [tap('CUT', Keyboard.X, true), tap('DELETE', Keyboard.DELETE)],
          [hold('UP', Keyboard.UP), hold('DOWN', Keyboard.DOWN)],
          [tap('BAR UP', Keyboard.PAGE_UP, false, true), tap('BAR DN', Keyboard.PAGE_DOWN, false, true)],
          [tap('PLAY', Keyboard.SPACE), tap('TEST', Keyboard.ENTER)],
          [tap('SAVE', Keyboard.S, true), tap('EXIT', Keyboard.Q, true)]
        ]);
      case 'anim':
        column([
          [mod('CTRL x1', Keyboard.CONTROL), mod('SHIFT x10', Keyboard.SHIFT)],
          [tap('< ANIM', Keyboard.Q), tap('ANIM >', Keyboard.E)],
          [tap('LEFT', Keyboard.LEFT, false, true), tap('RIGHT', Keyboard.RIGHT, false, true)],
          [tap('UP', Keyboard.UP, false, true), tap('DOWN', Keyboard.DOWN, false, true)],
          [tap('IDLE', Keyboard.SPACE), tap('REPLAY', Keyboard.ENTER)],
          [tap('GHOST', Keyboard.F), tap('FLIP', Keyboard.G)],
          [tap('SHEET', Keyboard.NUMBER_1), tap('OFFSETS', Keyboard.NUMBER_2)],
          [tap('SAVE', Keyboard.S, true), tap('EXIT', Keyboard.F4)]
        ]);
      case 'stage':
        column([
          [mod('CTRL', Keyboard.CONTROL), mod('SHIFT', Keyboard.SHIFT)],
          [tap('UNDO', Keyboard.Z, true), tap('REDO', Keyboard.Y, true)],
          [tap('COPY', Keyboard.C, true), tap('PASTE', Keyboard.V, true)],
          [tap('MODE', Keyboard.TAB), tap('DELETE', Keyboard.DELETE)],
          [tap('LEFT', Keyboard.LEFT, false, true), tap('RIGHT', Keyboard.RIGHT, false, true)],
          [tap('UP', Keyboard.UP, false, true), tap('DOWN', Keyboard.DOWN, false, true)],
          [hold('CAM <', Keyboard.A), hold('CAM >', Keyboard.D)],
          [hold('CAM UP', Keyboard.W), hold('CAM DN', Keyboard.S)],
          [tap('RESET', Keyboard.T), tap('TEST', Keyboard.ENTER)],
          [tap('SAVE', Keyboard.S, true), tap('EXIT', Keyboard.Q, true)]
        ]);
      default:
    }
  }

  function buildMenu():Void
  {
    var u = unit();
    var w = 230 * u;
    var x = (FlxG.stage.stageWidth - w) / 2;
    if (!menuOpen)
    {
      place(new TouchButton('EDITORS', function() {
        menuOpen = true;
      }), 16 * u + notch(), 12 * u, w, 60 * u);
      return;
    }
    // covers the menu behind, a tap on it closes the list
    var shade = new TouchButton('', function() {
      menuOpen = false;
    });
    place(shade, 0, 0, FlxG.stage.stageWidth, FlxG.stage.stageHeight);
    var entries:Array<TouchButton> = [];
    entries.push(new TouchButton('CHART EDITOR', function() {
      go(() -> new ChartEditorState());
    }));
    #if FEATURE_ANIMATION_EDITOR
    entries.push(new TouchButton('CHARACTER ANIMATIONS', function() {
      go(() -> new DebugBoundingState());
    }));
    #end
    #if FEATURE_STAGE_EDITOR
    entries.push(new TouchButton('STAGE EDITOR', function() {
      go(() -> new StageEditorState());
    }));
    #end
    entries.push(new TouchButton('CLOSE', function() {
      menuOpen = false;
    }));
    w = 440 * u;
    x = (FlxG.stage.stageWidth - w) / 2;
    var y = 150 * u;
    for (entry in entries)
    {
      place(entry, x, y, w, 90 * u);
      y += 100 * u;
    }
  }

  function go(next:flixel.util.typeLimit.NextState):Void
  {
    if (queue.length > 0) return;
    // the screen stands still while an editor loads, so say it before
    message('Loading...');
    queue.push(function() {});
    queue.push(function() {});
    queue.push(function() {
      flixel.addons.transition.FlxTransitionableState.skipNextTransIn = true;
      // the editors expect the same clean start that the debug menu gives them
      #if FEATURE_HAXEUI
      haxe.ui.Toolkit.styleSheet.clear('user');
      #end
      FlxG.switchState(next);
    });
  }

  function column(rows:Array<Array<TouchButton>>):Void
  {
    var u = unit();
    var w = 84 * u;
    var h = 50 * u;
    var gap = 4 * u;
    var width = w * 2 + gap;
    var x = onLeft ? 6 * u + notch() : FlxG.stage.stageWidth - width - 6 * u - notch();
    var y = 96 * u;
    var small = (width - gap * 2) / 3;
    var toggle = new TouchButton(hiddenButtons ? 'KEYS' : 'HIDE', function() {
      hiddenButtons = !hiddenButtons;
    });
    place(toggle, onLeft || !hiddenButtons ? x : x + width - small, y, small, 40 * u);
    if (!hiddenButtons)
    {
      place(new TouchButton('ZOOM', function() {
        // around the last place that was touched
        setZoom(zoom < 1.4 ? 1.5 : (zoom < 1.9 ? 2 : 1), pendingX, pendingY);
      }), x + small + gap, y, small, 40 * u);
      place(new TouchButton('SIDE', function() {
        onLeft = !onLeft;
      }), x + (small + gap) * 2, y, small, 40 * u);
    }
    if (hiddenButtons)
    {
      for (key => on in sticky) if (on) sendKey(KeyboardEvent.KEY_UP, key);
      sticky = [];
      rightNext = false;
      return;
    }
    y += 40 * u + gap;
    for (row in rows)
    {
      for (i in 0...row.length) place(row[i], x + i * (w + gap), y, w, h);
      y += h + gap;
    }
  }

  function notch():Float
  {
    #if mobile
    return Math.max(0, funkin.ui.FullScreenScaleMode.gameNotchSize.x) * unit();
    #else
    return 0;
    #end
  }

  function place(button:TouchButton, x:Float, y:Float, w:Float, h:Float):Void
  {
    button.setup(x, y, w, h, unit());
    addChild(button);
    buttons.push(button);
    refresh(button);
  }

  function refresh(button:TouchButton):Void
  {
    button.setOn(button == held || (button.modKey != 0 && sticky.get(button.modKey) == true) || (button.isRight && rightNext));
  }

  function mod(label:String, key:Int):TouchButton
  {
    var button = new TouchButton(label, function() {
      var on = sticky.get(key) != true;
      sticky.set(key, on);
      sendKey(on ? KeyboardEvent.KEY_DOWN : KeyboardEvent.KEY_UP, key);
    });
    button.modKey = key;
    return button;
  }

  function rightButton():TouchButton
  {
    var button = new TouchButton('R-CLICK', function() {
      rightNext = !rightNext;
    });
    button.isRight = true;
    return button;
  }

  /** Presses a key for two frames, together with control when needed. **/
  function tap(label:String, key:Int, control:Bool = false, repeat:Bool = false):TouchButton
  {
    var button = new TouchButton(label, function() {
      var add = control && sticky.get(Keyboard.CONTROL) != true;
      queue.push(function() {
        if (add) sendKey(KeyboardEvent.KEY_DOWN, Keyboard.CONTROL, true);
        sendKey(KeyboardEvent.KEY_DOWN, key, control);
      });
      queue.push(function() {});
      queue.push(function() {
        sendKey(KeyboardEvent.KEY_UP, key, control);
        if (add) sendKey(KeyboardEvent.KEY_UP, Keyboard.CONTROL);
      });
    });
    button.repeat = repeat;
    return button;
  }

  /** Keeps a key down for as long as the finger stays on the button. **/
  function hold(label:String, key:Int):TouchButton
  {
    var button = new TouchButton(label, function() {
      sendKey(KeyboardEvent.KEY_DOWN, key);
    });
    button.holdKey = key;
    return button;
  }

  function hit(x:Float, y:Float):Null<TouchButton>
  {
    var i = buttons.length - 1;
    while (i >= 0)
    {
      if (buttons[i].covers(x, y)) return buttons[i];
      i--;
    }
    return null;
  }

  function release():Void
  {
    var button = held;
    held = null;
    if (button == null) return;
    if (button.holdKey != 0) sendKey(KeyboardEvent.KEY_UP, button.holdKey);
    for (other in buttons) refresh(other);
  }

  // ------------------------------------------------------------------ sending input to the game

  function sendKey(type:String, key:Int, control:Bool = false):Void
  {
    var ctrl = control || sticky.get(Keyboard.CONTROL) == true;
    var alt = sticky.get(Keyboard.ALTERNATE) == true;
    var shift = sticky.get(Keyboard.SHIFT) == true;
    // letters need their character too, without it Flixel takes S to Z for F4 to F11
    var letter = (key >= Keyboard.A && key <= Keyboard.Z) ? key + 32 : ((key >= Keyboard.NUMBER_0 && key <= Keyboard.NUMBER_9) ? key : 0);
    FlxG.stage.dispatchEvent(new KeyboardEvent(type, true, false, letter, key, STANDARD, ctrl, alt, shift, ctrl));
  }

  function sendMouse(type:String, x:Float, y:Float, wheel:Float = 0):Void
  {
    var ctrl = sticky.get(Keyboard.CONTROL) == true;
    var alt = sticky.get(Keyboard.ALTERNATE) == true;
    var shift = sticky.get(Keyboard.SHIFT) == true;
    var event = new MouseEvent(type, true, false, x, y, null, ctrl, alt, shift, type == MouseEvent.MOUSE_DOWN, 0, wheel);
    event.stageX = realX(x);
    event.stageY = realY(y);
    passing = event;
    FlxG.stage.dispatchEvent(event);
    passing = null;
  }

  static function block(event:Event):Void
  {
    event.stopImmediatePropagation();
  }

  // ------------------------------------------------------------------ mouse (one finger)

  function onMouseDown(event:MouseEvent):Void
  {
    if (event == passing) return;
    var button = hit(event.stageX, event.stageY);
    if (button != null)
    {
      block(event);
      if (held != null) release();
      held = button;
      heldTime = 0;
      button.action();
      for (other in buttons) refresh(other);
      return;
    }
    if (!inEditor()) return;
    block(event);
    if (gesture || fingerCount > 1) return;
    pending = true;
    pendingTime = 0;
    pendingX = event.stageX;
    pendingY = event.stageY;
  }

  function pressPending():Void
  {
    pending = false;
    var type = rightNext ? MouseEvent.RIGHT_MOUSE_DOWN : MouseEvent.MOUSE_DOWN;
    if (rightNext)
    {
      rightNext = false;
      for (button in buttons) refresh(button);
    }
    downType = type;
    var x = pendingX;
    var y = pendingY;
    queue.push(function() {
      sendMouse(type, x, y);
    });
  }

  function onMouseMove(event:MouseEvent):Void
  {
    if (event == passing) return;
    if (held != null)
    {
      block(event);
      return;
    }
    if (!inEditor()) return;
    if (gesture && !middleDown)
    {
      block(event);
      return;
    }
    if (zoom != 1)
    {
      block(event);
      sendMouse(MouseEvent.MOUSE_MOVE, event.stageX, event.stageY);
    }
    if (pending && Math.abs(event.stageX - pendingX) + Math.abs(event.stageY - pendingY) > 12 * unit()) pressPending();
  }

  function onMouseUp(event:MouseEvent):Void
  {
    if (event == passing) return;
    if (held != null)
    {
      block(event);
      release();
      return;
    }
    if (!inEditor() && downType == null) return;
    block(event);
    if (pending) pressPending();
    if (downType != null) liftMouse(event.stageX, event.stageY);
  }

  function liftMouse(x:Float, y:Float):Void
  {
    var type = downType == MouseEvent.RIGHT_MOUSE_DOWN ? MouseEvent.RIGHT_MOUSE_UP : MouseEvent.MOUSE_UP;
    downType = null;
    // the game has to see the press for at least one frame
    queue.push(function() {});
    queue.push(function() {
      sendMouse(type, x, y);
    });
  }

  // ------------------------------------------------------------------ two fingers

  function onTouchBegin(event:TouchEvent):Void
  {
    if (!fingers.exists(event.touchPointID)) fingerCount++;
    fingers.set(event.touchPointID, new Point(event.stageX, event.stageY));
    if (hit(event.stageX, event.stageY) != null)
    {
      block(event);
      return;
    }
    if (!inEditor() || held != null || fingerCount != 2 || gesture) return;

    pending = false;
    if (downType != null) liftMouse(pendingX, pendingY);
    gesture = true;
    wheelRest = 0;
    var center = middle();
    lastX = center.x;
    lastY = center.y;
    lastGap = gap();
    pinching = false;
    gestureMoved = 0;
    gestureStretched = 0;
    if (page == 'anim' && zoom == 1)
    {
      middleDown = true;
      queue.push(function() {
        sendMouse(MouseEvent.MIDDLE_MOUSE_DOWN, center.x, center.y);
      });
    }
  }

  function onTouchMove(event:TouchEvent):Void
  {
    var finger = fingers.get(event.touchPointID);
    if (finger == null) return;
    finger.setTo(event.stageX, event.stageY);
    if (!gesture || fingerCount < 2 || !inEditor()) return;

    var u = unit();
    var center = middle();
    var wide = gap();
    var moveX = center.x - lastX;
    var moveY = center.y - lastY;
    var stretch = wide - lastGap;
    lastX = center.x;
    lastY = center.y;
    lastGap = wide;

    if (page == 'chart')
    {
      // a pinch magnifies, moving both fingers scrolls
      gestureMoved += Math.abs(moveX) + Math.abs(moveY);
      gestureStretched += stretch;
      if (!pinching && Math.abs(gestureStretched) > 50 * u && Math.abs(gestureStretched) > gestureMoved) pinching = true;
      if (pinching && wide > 0 && wide - stretch > 0) setZoom(zoom * wide / (wide - stretch), center.x, center.y);
    }
    if (zoom != 1)
    {
      moveView(FlxG.game.x + moveX, FlxG.game.y + moveY);
      return;
    }
    if (pinching) return;

    // one wheel step moves the chart by 50 pixels, the other editors zoom with the wheel
    wheelRest += page == 'chart' ? moveY / (50 * u) : stretch / (60 * u);
    if (Math.abs(wheelRest) < 0.25) return;
    var amount = page == 'chart' ? wheelRest : (wheelRest > 0 ? Math.floor(wheelRest) : Math.ceil(wheelRest));
    if (amount == 0) return;
    wheelRest -= amount;
    sendMouse(MouseEvent.MOUSE_WHEEL, center.x, center.y, amount);
  }

  function onTouchEnd(event:TouchEvent):Void
  {
    if (fingers.exists(event.touchPointID))
    {
      fingers.remove(event.touchPointID);
      fingerCount--;
    }
    if (middleDown)
    {
      middleDown = false;
      queue.push(function() {
        sendMouse(MouseEvent.MIDDLE_MOUSE_UP, event.stageX, event.stageY);
      });
    }
    if (fingerCount <= 0)
    {
      fingerCount = 0;
      gesture = false;
    }
  }

  function middle():Point
  {
    var result = new Point();
    var count = 0;
    for (finger in fingers)
    {
      result.x += finger.x;
      result.y += finger.y;
      count++;
    }
    if (count > 0) result.setTo(result.x / count, result.y / count);
    return result;
  }

  function gap():Float
  {
    var list = [for (finger in fingers) finger];
    return list.length < 2 ? 0 : Point.distance(list[0], list[1]);
  }

  // ------------------------------------------------------------------ messages

  function showToast(text:String):Void
  {
    if (toast != null) removeChild(toast);
    var u = unit();
    toast = TouchButton.makeText(text, Std.int(20 * u), FlxG.stage.stageWidth * 0.7);
    toast.background = true;
    toast.backgroundColor = 0x101018;
    toast.x = FlxG.stage.stageWidth * 0.15;
    toast.y = FlxG.stage.stageHeight - toast.height - 70 * u;
    addChild(toast);
    toastTime = 3 + text.length * 0.04;
  }
}

class TouchButton extends Sprite
{
  public var label:String;
  public var action:Void->Void;
  public var repeat:Bool = false;
  public var holdKey:Int = 0;
  public var modKey:Int = 0;
  public var isRight:Bool = false;

  var on:Bool = false;
  var w:Float = 0;
  var h:Float = 0;
  var text:Null<TextField> = null;

  public function new(label:String, action:Void->Void)
  {
    super();
    this.label = label;
    this.action = action;
  }

  public function setup(x:Float, y:Float, w:Float, h:Float, u:Float):Void
  {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    if (label == '')
    {
      draw();
      return;
    }
    var field = makeText(label, Std.int(17 * u), w);
    // long labels get smaller letters
    if (field.textWidth > w - 6 * u) field = makeText(label, Std.int(17 * u * (w - 8 * u) / field.textWidth), w);
    field.y = (h - field.height) / 2;
    addChild(field);
    text = field;
    draw();
  }

  public function setOn(value:Bool):Void
  {
    if (on == value) return;
    on = value;
    draw();
  }

  function draw():Void
  {
    graphics.clear();
    graphics.beginFill(on ? 0x2E9D5B : 0x23233A, on ? 0.95 : 0.8);
    graphics.drawRect(0, 0, w, h);
    graphics.endFill();
  }

  public function covers(px:Float, py:Float):Bool
  {
    return px >= x && px <= x + w && py >= y && py <= y + h;
  }

  public static function makeText(str:String, size:Int, width:Float):TextField
  {
    var name = '_sans';
    var path = Paths.font('vcr.ttf');
    if (openfl.utils.Assets.exists(path, openfl.utils.AssetType.FONT)) name = openfl.utils.Assets.getFont(path).fontName;
    var field = new TextField();
    field.selectable = false;
    field.mouseEnabled = false;
    field.multiline = true;
    field.wordWrap = true;
    field.width = width;
    field.defaultTextFormat = new TextFormat(name, size < 8 ? 8 : size, 0xFFFFFF, null, null, null, null, null, TextFormatAlign.CENTER);
    field.text = str;
    field.height = field.textHeight + size * 0.4;
    return field;
  }
}
#end
