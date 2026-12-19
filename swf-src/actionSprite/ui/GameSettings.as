package actionSprite.ui
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.events.FocusEvent;
   import flash.events.MouseEvent;
   
   public class GameSettings extends AbstractUi
   {
      
      private var _normal:MovieClip;
      
      private var _levelsTwenty:MovieClip;
      
      private var _colorMode:MovieClip;
      
      private var _collectMode:MovieClip;
      
      private var _enemiesZero:MovieClip;
      
      private var _snowStages:mySimpleButton;
      
      private var _levelsFive:MovieClip;
      
      private var _arcadeMode:MovieClip;
      
      private var _levelsTen:MovieClip;
      
      private var _beachStages:mySimpleButton;
      
      private var _playersTwo:MovieClip;
      
      private var _playersThree:Sprite;
      
      private var _playersFour:Sprite;
      
      private var _factoryStages:mySimpleButton;
      
      private var _easy:MovieClip;
      
      private var _levelsFifteen:MovieClip;
      
      private var _enemiesThree:MovieClip;
      
      private var _playersOne:MovieClip;
      
      private var _disceStages:mySimpleButton;
      
      private var _showMenuArr:Array;
      
      private var _mineStages:mySimpleButton;
      
      private var _choose:MovieClip;
      
      private var _showMenu:MovieClip;
      
      private var _confirm:mySimpleButton;
      
      private var _killMode:MovieClip;
      
      private var _mapMenu:MovieClip;
      
      private var _randomStages:mySimpleButton;
      
      private var _centerStages:mySimpleButton;
      
      private var _back:mySimpleButton;
      
      private var _hard:MovieClip;
      
      private var _enemiesTwo:MovieClip;
      
      private var _enemiesOne:MovieClip;
      
      public function GameSettings(param1:UiManager)
      {
         super(param1);
      }
      
      private function playersTwoHandle(param1:MouseEvent) : void
      {
         _playersOne.gotoAndStop(1);
         _playersTwo.gotoAndStop(2);
         _enemiesThree.gotoAndStop(3);
         _manager.enemiesNum = 2;
         _enemiesOne.gotoAndStop(1);
         _enemiesTwo.gotoAndStop(2);
         if(_manager.gameMode == "arcade")
         {
            _enemiesZero.removeEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
            _enemiesZero.gotoAndStop(3);
         }
         else
         {
            _enemiesZero.gotoAndStop(1);
            _enemiesZero.addEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
         }
         _enemiesOne.addEventListener(MouseEvent.MOUSE_DOWN,enemiesOneHandle);
         _enemiesTwo.addEventListener(MouseEvent.MOUSE_DOWN,enemiesTwoHandle);
         _enemiesThree.removeEventListener(MouseEvent.MOUSE_DOWN,enemiesThreeHandle);
         _manager.playerNum = 2;
         drawPlayersBtn(_playersThree,false);
         drawPlayersBtn(_playersFour,false);
         _enemiesTwo.alpha = 1;
         _enemiesOne.alpha = 1;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function backHandle(param1:MouseEvent) : void
      {
         _manager.back(this);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function factoryStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(5);
         _manager.stages = "Factory";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function killOverHandle(param1:MouseEvent) : void
      {
         _killMode.gotoAndStop(3);
         _killMode.addEventListener(MouseEvent.MOUSE_OUT,killOutHandle);
         _manager.soundManager.creatSound("menuTouch");
      }
      
      private function enemiesTwoHandle(param1:MouseEvent) : void
      {
         if(_manager.playerNum >= 3)
         {
            pickEnemies(2);
            _manager.soundManager.creatSound("menuPress");
            return;
         }
         _enemiesTwo.gotoAndStop(2);
         if(_manager.playerNum == 1)
         {
            _enemiesOne.gotoAndStop(1);
            _enemiesThree.gotoAndStop(1);
         }
         else
         {
            _enemiesOne.gotoAndStop(1);
            if(_manager.gameMode != "arcade")
            {
               _enemiesZero.gotoAndStop(1);
            }
         }
         _manager.enemiesNum = 2;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function randomStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(1);
         _manager.stages = "random";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function levelsFiveHandle(param1:MouseEvent) : void
      {
         _levelsFive.gotoAndStop(2);
         _levelsTen.gotoAndStop(1);
         _levelsFifteen.gotoAndStop(1);
         _levelsTwenty.gotoAndStop(1);
         _manager.levels = 5;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function backOverHandle(param1:MouseEvent) : void
      {
         _manager.soundManager.creatSound("menuTouch");
      }
      
      private function levelsTwentyHandle(param1:MouseEvent) : void
      {
         _levelsTwenty.gotoAndStop(2);
         _levelsFive.gotoAndStop(1);
         _levelsTen.gotoAndStop(1);
         _levelsFifteen.gotoAndStop(1);
         _manager.levels = 20;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function playersOneHandle(param1:MouseEvent) : void
      {
         _playersOne.gotoAndStop(2);
         _playersTwo.gotoAndStop(1);
         _enemiesZero.gotoAndStop(3);
         _enemiesOne.addEventListener(MouseEvent.MOUSE_DOWN,enemiesOneHandle);
         _enemiesTwo.addEventListener(MouseEvent.MOUSE_DOWN,enemiesTwoHandle);
         _enemiesThree.addEventListener(MouseEvent.MOUSE_DOWN,enemiesThreeHandle);
         _enemiesZero.removeEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
         _manager.playerNum = 1;
         drawPlayersBtn(_playersThree,false);
         drawPlayersBtn(_playersFour,false);
         _enemiesTwo.alpha = 1;
         _enemiesOne.alpha = 1;
         _manager.enemiesNum = 3;
         _enemiesTwo.gotoAndStop(1);
         _enemiesOne.gotoAndStop(1);
         _enemiesThree.gotoAndStop(2);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function enemiesOneHandle(param1:MouseEvent) : void
      {
         if(_manager.playerNum >= 3)
         {
            pickEnemies(1);
            _manager.soundManager.creatSound("menuPress");
            return;
         }
         _enemiesOne.gotoAndStop(2);
         if(_manager.playerNum == 1)
         {
            _enemiesTwo.gotoAndStop(1);
            _enemiesThree.gotoAndStop(1);
         }
         else if(_manager.gameMode == "arcade")
         {
            _enemiesTwo.gotoAndStop(1);
         }
         else
         {
            _enemiesTwo.gotoAndStop(1);
            _enemiesZero.gotoAndStop(1);
         }
         _manager.enemiesNum = 1;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function centerStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(7);
         _manager.stages = "Center";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function levelsFifteenHandle(param1:MouseEvent) : void
      {
         _levelsFifteen.gotoAndStop(2);
         _levelsFive.gotoAndStop(1);
         _levelsTen.gotoAndStop(1);
         _levelsTwenty.gotoAndStop(1);
         _manager.levels = 15;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function easyHandle(param1:MouseEvent) : void
      {
         _easy.gotoAndStop(2);
         _normal.gotoAndStop(1);
         _hard.gotoAndStop(1);
         _manager.difficulty = "easy";
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function beachStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(2);
         _manager.stages = "Beach";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      override protected function initData() : void
      {
         _manager.playerNum = 1;
         _manager.gameMode = "arcade";
         _arcadeMode.gotoAndStop(2);
         _arcadeMode.removeEventListener(MouseEvent.ROLL_OVER,arcadeOverHandle);
         _manager.enemiesNum = 3;
         _enemiesZero.gotoAndStop(3);
         _enemiesThree.gotoAndStop(2);
         _manager.levels = 5;
         _manager.stages = "random";
         _manager.difficulty = "easy";
         _easy.gotoAndStop(2);
         _showMenuArr = new Array(_randomStages,_snowStages,_disceStages,_factoryStages,_beachStages,_mineStages,_centerStages);
      }
      
      private function collectOverHandle(param1:MouseEvent) : void
      {
         _collectMode.gotoAndStop(3);
         _collectMode.addEventListener(MouseEvent.MOUSE_OUT,collectOutHandle);
         _manager.soundManager.creatSound("menuTouch");
      }
      
      private function snowStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(3);
         _manager.stages = "Snow";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function mapMenuHandle(param1:MouseEvent) : void
      {
         trace("点击了一次mapMenu....");
         _mc.addChild(_showMenu);
         _manager.stageContainer.focus = _showMenu;
         _mapMenu.removeEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _showMenu.addEventListener(FocusEvent.FOCUS_OUT,showMenuFocusHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function colorOutHandle(param1:MouseEvent) : void
      {
         _colorMode.gotoAndStop(1);
      }
      
      private function confirmHandle(param1:MouseEvent) : void
      {
         _manager.gameSettings_confirm();
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function hardHandle(param1:MouseEvent) : void
      {
         _easy.gotoAndStop(1);
         _normal.gotoAndStop(1);
         _hard.gotoAndStop(2);
         _manager.difficulty = "hard";
         _manager.soundManager.creatSound("menuPress");
      }
      
      override protected function init() : void
      {
         super.init();
         setMc("gameSettings");
      }
      
      private function collectOutHandle(param1:MouseEvent) : void
      {
         _collectMode.gotoAndStop(1);
      }
      
      private function confirmOverHandle(param1:MouseEvent) : void
      {
         _manager.soundManager.creatSound("menuTouch");
      }
      
      private function focusOutHandle(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _showMenuArr.length)
         {
            if(param1.target == _showMenuArr[_loc2_])
            {
               trace("被点击的 是 菜单列表之一...");
               _manager.stageContainer.removeEventListener(MouseEvent.MOUSE_DOWN,focusOutHandle);
               _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
               return;
            }
            _loc2_++;
         }
         trace("被点击的 不是 菜单列表之一...");
         _mc.removeChild(_showMenu);
         _manager.stageContainer.removeEventListener(MouseEvent.MOUSE_DOWN,focusOutHandle);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
      }
      
      private function killHandle(param1:MouseEvent) : void
      {
         _killMode.gotoAndStop(2);
         _killMode.removeEventListener(MouseEvent.ROLL_OVER,killOverHandle);
         _killMode.removeEventListener(MouseEvent.MOUSE_OUT,killOutHandle);
         _arcadeMode.gotoAndStop(1);
         _arcadeMode.addEventListener(MouseEvent.ROLL_OVER,arcadeOverHandle);
         _collectMode.gotoAndStop(1);
         _collectMode.addEventListener(MouseEvent.ROLL_OVER,collectOverHandle);
         _colorMode.gotoAndStop(1);
         _colorMode.addEventListener(MouseEvent.ROLL_OVER,colorOverHandle);
         if(_manager.playerNum == 2)
         {
            if(_enemiesZero.currentFrame == 3)
            {
               _enemiesZero.gotoAndStop(1);
               _enemiesZero.addEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
            }
         }
         _manager.gameMode = "kill";
         if(_manager.playerNum >= 3)
         {
            setPlayers(_manager.playerNum);
         }
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function arcadeOverHandle(param1:MouseEvent) : void
      {
         _arcadeMode.gotoAndStop(3);
         _arcadeMode.addEventListener(MouseEvent.MOUSE_OUT,arcadeOutHandle);
         _manager.soundManager.creatSound("menuTouch");
      }
      
      private function disceStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(4);
         _manager.stages = "Disce";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function arcadeHandle(param1:MouseEvent) : void
      {
         _arcadeMode.gotoAndStop(2);
         _arcadeMode.removeEventListener(MouseEvent.ROLL_OVER,arcadeOverHandle);
         _arcadeMode.removeEventListener(MouseEvent.MOUSE_OUT,arcadeOutHandle);
         _killMode.gotoAndStop(1);
         _killMode.addEventListener(MouseEvent.ROLL_OVER,killOverHandle);
         _collectMode.gotoAndStop(1);
         _collectMode.addEventListener(MouseEvent.ROLL_OVER,collectOverHandle);
         _colorMode.gotoAndStop(1);
         _colorMode.addEventListener(MouseEvent.ROLL_OVER,colorOverHandle);
         if(_manager.playerNum == 2)
         {
            if(_enemiesZero.currentFrame != 3)
            {
               _enemiesZero.gotoAndStop(3);
               _enemiesZero.removeEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
            }
            if(_manager.enemiesNum == 0)
            {
               _manager.enemiesNum = 1;
               _enemiesOne.gotoAndStop(2);
            }
         }
         _manager.gameMode = "arcade";
         if(_manager.playerNum >= 3)
         {
            setPlayers(_manager.playerNum);
         }
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function killOutHandle(param1:MouseEvent) : void
      {
         _killMode.gotoAndStop(1);
      }
      
      private function enemiesThreeHandle(param1:MouseEvent) : void
      {
         if(_manager.playerNum >= 3)
         {
            pickEnemies(3);
            _manager.soundManager.creatSound("menuPress");
            return;
         }
         _enemiesThree.gotoAndStop(2);
         if(_manager.playerNum == 1)
         {
            _enemiesTwo.gotoAndStop(1);
            _enemiesOne.gotoAndStop(1);
         }
         _manager.enemiesNum = 3;
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function colorHandle(param1:MouseEvent) : void
      {
         _colorMode.gotoAndStop(2);
         _colorMode.removeEventListener(MouseEvent.ROLL_OVER,colorOverHandle);
         _colorMode.removeEventListener(MouseEvent.MOUSE_OUT,colorOutHandle);
         _arcadeMode.gotoAndStop(1);
         _arcadeMode.addEventListener(MouseEvent.ROLL_OVER,arcadeOverHandle);
         _killMode.gotoAndStop(1);
         _killMode.addEventListener(MouseEvent.ROLL_OVER,killOverHandle);
         _collectMode.gotoAndStop(1);
         _collectMode.addEventListener(MouseEvent.ROLL_OVER,collectOverHandle);
         if(_manager.playerNum == 2)
         {
            if(_enemiesZero.currentFrame == 3)
            {
               _enemiesZero.gotoAndStop(1);
               _enemiesZero.addEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
            }
         }
         _manager.gameMode = "color";
         if(_manager.playerNum >= 3)
         {
            setPlayers(_manager.playerNum);
         }
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function showMenuFocusHandle(param1:FocusEvent) : void
      {
         trace("showMenu 失去焦点...");
         _showMenu.removeEventListener(FocusEvent.FOCUS_OUT,showMenuFocusHandle);
         _manager.stageContainer.addEventListener(MouseEvent.MOUSE_DOWN,focusOutHandle);
      }
      
      private function mineStagesHandle(param1:MouseEvent) : void
      {
         _choose.gotoAndStop(6);
         _manager.stages = "Mine";
         _mc.removeChild(_showMenu);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function enemiesZeroHandle(param1:MouseEvent) : void
      {
         if(_manager.playerNum >= 3)
         {
            pickEnemies(0);
            _manager.soundManager.creatSound("menuPress");
            return;
         }
         _enemiesZero.gotoAndStop(2);
         if(_manager.playerNum == 2)
         {
            _enemiesTwo.gotoAndStop(1);
            _enemiesOne.gotoAndStop(1);
         }
         _manager.enemiesNum = 0;
         _manager.soundManager.creatSound("menuPress");
      }
      
      override protected function initView() : void
      {
         super.initView();
         _arcadeMode = _mc.getChildByName("arcadeMode") as MovieClip;
         _arcadeMode.stop();
         _arcadeMode.mouseChildren = false;
         _killMode = _mc.getChildByName("killMode") as MovieClip;
         _killMode.stop();
         _killMode.mouseChildren = false;
         _collectMode = _mc.getChildByName("collectMode") as MovieClip;
         _collectMode.stop();
         _collectMode.mouseChildren = false;
         _colorMode = _mc.getChildByName("colorMode") as MovieClip;
         _colorMode.stop();
         _colorMode.mouseChildren = false;
         _playersOne = _mc.getChildByName("playersOne") as MovieClip;
         _playersTwo = _mc.getChildByName("playersTwo") as MovieClip;
         _playersTwo.stop();
         _playersThree = makePlayersBtn("3",312);
         _playersFour = makePlayersBtn("4",378);
         _enemiesOne = _mc.getChildByName("enemiesOne") as MovieClip;
         _enemiesOne.stop();
         _enemiesTwo = _mc.getChildByName("enemiesTwo") as MovieClip;
         _enemiesTwo.stop();
         _enemiesThree = _mc.getChildByName("enemiesThree") as MovieClip;
         _enemiesThree.stop();
         _enemiesZero = _mc.getChildByName("enemiesZero") as MovieClip;
         _enemiesZero.stop();
         _levelsFive = _mc.getChildByName("levelsFive") as MovieClip;
         _levelsTen = _mc.getChildByName("levelsTen") as MovieClip;
         _levelsTen.stop();
         _levelsFifteen = _mc.getChildByName("levelsFifteen") as MovieClip;
         _levelsFifteen.stop();
         _levelsTwenty = _mc.getChildByName("levelsTwenty") as MovieClip;
         _levelsTwenty.stop();
         _mapMenu = _mc.getChildByName("mapMenu") as MovieClip;
         _showMenu = _mc.getChildByName("showMenu") as MovieClip;
         _mc.removeChild(_showMenu);
         _choose = _mapMenu.getChildByName("choose") as MovieClip;
         _choose.gotoAndStop(1);
         _randomStages = _showMenu.getChildByName("randomStages") as mySimpleButton;
         _snowStages = _showMenu.getChildByName("snowStages") as mySimpleButton;
         _disceStages = _showMenu.getChildByName("disceStages") as mySimpleButton;
         _factoryStages = _showMenu.getChildByName("factoryStages") as mySimpleButton;
         _beachStages = _showMenu.getChildByName("beachStages") as mySimpleButton;
         _mineStages = _showMenu.getChildByName("mineStages") as mySimpleButton;
         _centerStages = _showMenu.getChildByName("centerStages") as mySimpleButton;
         _easy = _mc.getChildByName("easy") as MovieClip;
         _normal = _mc.getChildByName("normal") as MovieClip;
         _normal.stop();
         _hard = _mc.getChildByName("hard") as MovieClip;
         _hard.stop();
         _confirm = _mc.getChildByName("confirm") as mySimpleButton;
         _back = _mc.getChildByName("back") as mySimpleButton;
      }
      
      private function colorOverHandle(param1:MouseEvent) : void
      {
         _colorMode.gotoAndStop(3);
         _colorMode.addEventListener(MouseEvent.MOUSE_OUT,colorOutHandle);
         _manager.soundManager.creatSound("menuTouch");
      }
      
      override protected function initListener() : void
      {
         super.initListener();
         _arcadeMode.addEventListener(MouseEvent.MOUSE_DOWN,arcadeHandle);
         _arcadeMode.addEventListener(MouseEvent.ROLL_OVER,arcadeOverHandle);
         _killMode.addEventListener(MouseEvent.MOUSE_DOWN,killHandle);
         _killMode.addEventListener(MouseEvent.ROLL_OVER,killOverHandle);
         _collectMode.addEventListener(MouseEvent.MOUSE_DOWN,collectHandle);
         _collectMode.addEventListener(MouseEvent.ROLL_OVER,collectOverHandle);
         _colorMode.addEventListener(MouseEvent.MOUSE_DOWN,colorHandle);
         _colorMode.addEventListener(MouseEvent.ROLL_OVER,colorOverHandle);
         _playersOne.addEventListener(MouseEvent.MOUSE_DOWN,playersOneHandle);
         _playersTwo.addEventListener(MouseEvent.MOUSE_DOWN,playersTwoHandle);
         _playersThree.addEventListener(MouseEvent.MOUSE_DOWN,playersThreeHandle);
         _playersFour.addEventListener(MouseEvent.MOUSE_DOWN,playersFourHandle);
         _enemiesOne.addEventListener(MouseEvent.MOUSE_DOWN,enemiesOneHandle);
         _enemiesTwo.addEventListener(MouseEvent.MOUSE_DOWN,enemiesTwoHandle);
         _enemiesThree.addEventListener(MouseEvent.MOUSE_DOWN,enemiesThreeHandle);
         _levelsFive.addEventListener(MouseEvent.MOUSE_DOWN,levelsFiveHandle);
         _levelsTen.addEventListener(MouseEvent.MOUSE_DOWN,levelsTenHandle);
         _levelsFifteen.addEventListener(MouseEvent.MOUSE_DOWN,levelsFifteenHandle);
         _levelsTwenty.addEventListener(MouseEvent.MOUSE_DOWN,levelsTwentyHandle);
         _mapMenu.addEventListener(MouseEvent.MOUSE_DOWN,mapMenuHandle);
         _randomStages.addEventListener(MouseEvent.MOUSE_DOWN,randomStagesHandle);
         _snowStages.addEventListener(MouseEvent.MOUSE_DOWN,snowStagesHandle);
         _disceStages.addEventListener(MouseEvent.MOUSE_DOWN,disceStagesHandle);
         _factoryStages.addEventListener(MouseEvent.MOUSE_DOWN,factoryStagesHandle);
         _beachStages.addEventListener(MouseEvent.MOUSE_DOWN,beachStagesHandle);
         _mineStages.addEventListener(MouseEvent.MOUSE_DOWN,mineStagesHandle);
         _centerStages.addEventListener(MouseEvent.MOUSE_DOWN,centerStagesHandle);
         _easy.addEventListener(MouseEvent.MOUSE_DOWN,easyHandle);
         _normal.addEventListener(MouseEvent.MOUSE_DOWN,normalHandle);
         _hard.addEventListener(MouseEvent.MOUSE_DOWN,hardHandle);
         _confirm.addEventListener(MouseEvent.MOUSE_DOWN,confirmHandle);
         _confirm.addEventListener(MouseEvent.ROLL_OVER,confirmOverHandle);
         _back.addEventListener(MouseEvent.MOUSE_DOWN,backHandle);
         _back.addEventListener(MouseEvent.ROLL_OVER,backOverHandle);
      }
      
      private function arcadeOutHandle(param1:MouseEvent) : void
      {
         _arcadeMode.gotoAndStop(1);
      }
      
      private function normalHandle(param1:MouseEvent) : void
      {
         _easy.gotoAndStop(1);
         _normal.gotoAndStop(2);
         _hard.gotoAndStop(1);
         _manager.difficulty = "normal";
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function collectHandle(param1:MouseEvent) : void
      {
         _collectMode.gotoAndStop(2);
         _collectMode.removeEventListener(MouseEvent.ROLL_OVER,collectOverHandle);
         _collectMode.removeEventListener(MouseEvent.MOUSE_OUT,collectOutHandle);
         _killMode.gotoAndStop(1);
         _killMode.addEventListener(MouseEvent.ROLL_OVER,killOverHandle);
         _arcadeMode.gotoAndStop(1);
         _arcadeMode.addEventListener(MouseEvent.ROLL_OVER,arcadeOverHandle);
         _colorMode.gotoAndStop(1);
         _colorMode.addEventListener(MouseEvent.ROLL_OVER,colorOverHandle);
         if(_manager.playerNum == 2)
         {
            if(_enemiesZero.currentFrame == 3)
            {
               _enemiesZero.gotoAndStop(1);
               _enemiesZero.addEventListener(MouseEvent.MOUSE_DOWN,enemiesZeroHandle);
            }
         }
         _manager.gameMode = "collect";
         if(_manager.playerNum >= 3)
         {
            setPlayers(_manager.playerNum);
         }
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function levelsTenHandle(param1:MouseEvent) : void
      {
         _levelsTen.gotoAndStop(2);
         _levelsFive.gotoAndStop(1);
         _levelsFifteen.gotoAndStop(1);
         _levelsTwenty.gotoAndStop(1);
         _manager.levels = 10;
         _manager.soundManager.creatSound("menuPress");
      }

      private function makePlayersBtn(param1:String, param2:Number) : Sprite
      {
         var _sp:Sprite = null;
         var _tf:TextField = null;
         var _fmt:TextFormat = null;
         _sp = new Sprite();
         _sp.x = param2;
         _sp.y = 204;
         _sp.buttonMode = true;
         _tf = new TextField();
         _tf.width = 62;
         _tf.height = 30;
         _tf.y = 3;
         _tf.selectable = false;
         _tf.mouseEnabled = false;
         _fmt = new TextFormat("Arial",20,16777215,true);
         _fmt.align = "center";
         _tf.defaultTextFormat = _fmt;
         _tf.text = param1;
         _sp.addChild(_tf);
         _mc.addChild(_sp);
         drawPlayersBtn(_sp,false);
         return _sp;
      }
      
      private function drawPlayersBtn(param1:Sprite, param2:Boolean) : void
      {
         if(param1 == null)
         {
            return;
         }
         param1.graphics.clear();
         param1.graphics.lineStyle(param2 ? 2 : 0,4097768);
         param1.graphics.beginFill(param2 ? 8369407 : 11919871);
         param1.graphics.drawRect(0,0,62,30);
         param1.graphics.endFill();
      }
      
      private function playersThreeHandle(param1:MouseEvent) : void
      {
         setPlayers(3);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function playersFourHandle(param1:MouseEvent) : void
      {
         setPlayers(4);
         _manager.soundManager.creatSound("menuPress");
      }
      
      private function setPlayers(param1:int) : void
      {
         var _max:int = 0;
         var _min:int = 0;
         var _btns:Array = null;
         var _hs:Array = null;
         var _ks:Array = null;
         var _i:int = 0;
         _max = 4 - param1;
         _min = (param1 == 3 && _manager.gameMode == "arcade") ? 1 : 0;
         _playersOne.gotoAndStop(1);
         _playersTwo.gotoAndStop(1);
         drawPlayersBtn(_playersThree,param1 == 3);
         drawPlayersBtn(_playersFour,param1 == 4);
         _manager.playerNum = param1;
         _manager.enemiesNum = _max;
         _btns = new Array(_enemiesThree,_enemiesTwo,_enemiesOne,_enemiesZero);
         _hs = new Array(enemiesThreeHandle,enemiesTwoHandle,enemiesOneHandle,enemiesZeroHandle);
         _ks = new Array(3,2,1,0);
         _i = 0;
         while(_i < 4)
         {
            _btns[_i].removeEventListener(MouseEvent.MOUSE_DOWN,_hs[_i]);
            if(_ks[_i] >= _min && _ks[_i] <= _max)
            {
               _btns[_i].alpha = 1;
               _btns[_i].gotoAndStop(_ks[_i] == _max ? 2 : 1);
               _btns[_i].addEventListener(MouseEvent.MOUSE_DOWN,_hs[_i]);
            }
            else if(_btns[_i].totalFrames >= 3)
            {
               _btns[_i].alpha = 1;
               _btns[_i].gotoAndStop(3);
            }
            else
            {
               _btns[_i].gotoAndStop(1);
               _btns[_i].alpha = 0.35;
            }
            _i++;
         }
      }
      
      private function pickEnemies(param1:int) : void
      {
         var _btns:Array = null;
         var _ks:Array = null;
         var _i:int = 0;
         _btns = new Array(_enemiesThree,_enemiesTwo,_enemiesOne,_enemiesZero);
         _ks = new Array(3,2,1,0);
         _i = 0;
         while(_i < 4)
         {
            if(_btns[_i].currentFrame != 3 && _btns[_i].alpha == 1)
            {
               _btns[_i].gotoAndStop(_ks[_i] == param1 ? 2 : 1);
            }
            _i++;
         }
         _manager.enemiesNum = param1;
      }
   }
}

