package actionSprite.ui
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.geom.Matrix;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class GameInterFace extends AbstractUi
   {
      
      private var _blueLife:TextField;
      
      private var _blueInterFace:MovieClip;
      
      private var _uiArr:Array;
      
      private var _lifeDataChange:Array;
      
      private var _totalLevel:TextField;
      
      private var _yellowFaceMc:MovieClip;
      
      private var _bombDataChange:Array;
      
      private var _yellowSpeed:TextField;
      
      private var _pinkInterFace:MovieClip;
      
      private var _blueSpeed:TextField;
      
      private var _pinkBomb:TextField;
      
      private var _greenSpeed:TextField;
      
      private var _powerDataChange:Array;
      
      private var _yellowScore:TextField;
      
      private var _greenBomb:TextField;
      
      private var _yellowBomb:TextField;
      
      private var _blueScore:TextField;
      
      private var _greenScore:TextField;
      
      private var _pinkLife:TextField;
      
      private var _pinkSpeed:TextField;
      
      private var _yellowInterFace:MovieClip;
      
      private var _greenLife:TextField;
      
      private var _yellowLife:TextField;
      
      private var _yellowPower:TextField;
      
      private var _pinkScore:TextField;
      
      private var _bluePower:TextField;
      
      private var _speedDataChange:Array;
      
      private var _currentLevel:TextField;
      
      private var _greenPower:TextField;
      
      private var _blueFaceMc:MovieClip;
      
      private var _blueBomb:TextField;
      
      private var _yellowUi:MovieClip;
      
      private var _pinkFaceMc:MovieClip;
      
      private var _scoreStr:String;
      
      private var _time:TextField;
      
      private var _blueUi:MovieClip;
      
      private var _pinkPower:TextField;
      
      private var _defaultTextCol:Array;
      
      private var _greenInterFace:MovieClip;
      
      private var _greenUi:MovieClip;
      
      private var _pinkUi:MovieClip;
      
      private var _pauseBtn:mySimpleButton;
      
      private var _scoreDataChange:Array;
      
      private var _setTextCol:Array;
      
      private var _greenFaceMc:MovieClip;
      
      public function GameInterFace(param1:UiManager)
      {
         super(param1);
      }
      
      public function setGreenBomb(param1:int) : void
      {
         _greenBomb.text = String(param1);
      }
      
      private function setFaceMc() : void
      {
         switch(_manager.gameMode)
         {
            case "arcade":
               _blueFaceMc.gotoAndStop(7);
               _pinkFaceMc.gotoAndStop(7);
               _yellowFaceMc.gotoAndStop(7);
               _greenFaceMc.gotoAndStop(7);
               _scoreStr = "";
               break;
            case "kill":
               _blueFaceMc.gotoAndStop(1);
               _pinkFaceMc.gotoAndStop(1);
               _yellowFaceMc.gotoAndStop(1);
               _greenFaceMc.gotoAndStop(1);
               _scoreStr = "/10";
               break;
            case "collect":
               _blueFaceMc.gotoAndStop(6);
               _pinkFaceMc.gotoAndStop(6);
               _yellowFaceMc.gotoAndStop(6);
               _greenFaceMc.gotoAndStop(6);
               _scoreStr = "/10";
               break;
            case "color":
               _blueFaceMc.gotoAndStop(3);
               _pinkFaceMc.gotoAndStop(2);
               _yellowFaceMc.gotoAndStop(4);
               _greenFaceMc.gotoAndStop(5);
               _scoreStr = "/50";
         }
      }
      
      public function get lifeDataChange() : Array
      {
         return _lifeDataChange;
      }
      
      public function setPinkLife(param1:int) : void
      {
         _pinkLife.text = String(param1);
      }
      
      public function setBlueScore(param1:int) : void
      {
         _blueScore.text = String(param1) + _scoreStr;
      }
      
      public function get scoreDataChange() : Array
      {
         return _scoreDataChange;
      }
      
      public function setPinkSpeed(param1:Number) : void
      {
         _pinkSpeed.text = String(param1);
      }
      
      public function get bombDataChange() : Array
      {
         return _bombDataChange;
      }
      
      public function setGreenLife(param1:int) : void
      {
         _greenLife.text = String(param1);
      }
      
      public function get setTextCol() : Array
      {
         return _setTextCol;
      }
      
      private function changePinkCol() : void
      {
         if(_pinkScore.textColor != 16711680)
         {
            _pinkScore.textColor = 16711680;
         }
         else if(_pinkScore.textColor == 16711680)
         {
            _pinkScore.textColor = 16777215;
         }
      }
      
      public function setYellowSpeed(param1:Number) : void
      {
         _yellowSpeed.text = String(param1);
      }
      
      public function setBluePower(param1:int) : void
      {
         _bluePower.text = String(param1);
      }
      
      public function setBlueBomb(param1:int) : void
      {
         _blueBomb.text = String(param1);
      }
      
      private function defaultPinkCol() : void
      {
         _pinkScore.textColor = 6634002;
      }
      
      private function changeYellowCol() : void
      {
         if(_yellowScore.textColor != 16711680)
         {
            _yellowScore.textColor = 16711680;
         }
         else if(_yellowScore.textColor == 16711680)
         {
            _yellowScore.textColor = 16777215;
         }
      }
      
      public function setPinkScore(param1:int) : void
      {
         _pinkScore.text = String(param1) + _scoreStr;
      }
      
      public function setYellowScore(param1:int) : void
      {
         _yellowScore.text = String(param1) + _scoreStr;
      }
      
      override protected function initData() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:BitmapData = null;
         var _loc3_:Bitmap = null;
         _currentLevel.text = "1";
         _totalLevel.text = String(_manager.levels);
         _blueLife.text = "--";
         _blueBomb.text = "--";
         _bluePower.text = "--";
         _blueSpeed.text = "--";
         _blueScore.text = "--";
         _pinkLife.text = "--";
         _pinkBomb.text = "--";
         _pinkPower.text = "--";
         _pinkSpeed.text = "--";
         _pinkScore.text = "--";
         _yellowLife.text = "--";
         _yellowBomb.text = "--";
         _yellowPower.text = "--";
         _yellowSpeed.text = "--";
         _yellowScore.text = "--";
         _greenLife.text = "--";
         _greenBomb.text = "--";
         _greenPower.text = "--";
         _greenSpeed.text = "--";
         _greenScore.text = "--";
         _bombDataChange = new Array();
         _lifeDataChange = new Array();
         _powerDataChange = new Array();
         _speedDataChange = new Array();
         _scoreDataChange = new Array();
         _setTextCol = new Array();
         _defaultTextCol = new Array();
         _bombDataChange.push(setBlueBomb,setPinkBomb,setYellowBomb,setGreenBomb);
         _lifeDataChange.push(setBlueLife,setPinkLife,setYellowLife,setGreenLife);
         _powerDataChange.push(setBluePower,setPinkPower,setYellowPower,setGreenPower);
         _speedDataChange.push(setBlueSpeed,setPinkSpeed,setYellowSpeed,setGreenSpeed);
         _scoreDataChange.push(setBlueScore,setPinkScore,setYellowScore,setGreenScore);
         _setTextCol.push(changeBlueCol,changePinkCol,changeYellowCol,changeGreenCol);
         _defaultTextCol.push(defaultBlueCol,defaultPinkCol,defaultYellowCol,defaultGreenCol);
         _loc1_ = _mc.getChildByName("interFaceFrame") as MovieClip;
         _mc.removeChild(_loc1_);
         _loc2_ = new BitmapData(620 * UiManager.hdScale,460 * UiManager.hdScale,true,1);
         _loc2_.draw(_loc1_,new Matrix(UiManager.hdScale,0,0,UiManager.hdScale),null,null,null,true);
         _loc3_ = new Bitmap(_loc2_,"auto",true);
         _loc3_.scaleX = 1 / UiManager.hdScale;
         _loc3_.scaleY = 1 / UiManager.hdScale;
         _loc3_.x -= 5.5;
         _mc.addChildAt(_loc3_,0);
      }
      
      private function defaultGreenCol() : void
      {
         _greenScore.textColor = 6634002;
      }
      
      public function get powerDataChange() : Array
      {
         return _powerDataChange;
      }
      
      public function setPinkPower(param1:int) : void
      {
         _pinkPower.text = String(param1);
      }
      
      private function changeBlueCol() : void
      {
         if(_blueScore.textColor != 16711680)
         {
            _blueScore.textColor = 16711680;
         }
         else if(_blueScore.textColor == 16711680)
         {
            _blueScore.textColor = 16777215;
         }
      }
      
      public function setBlueLife(param1:int) : void
      {
         _blueLife.text = String(param1);
      }
      
      public function setGreenSpeed(param1:Number) : void
      {
         _greenSpeed.text = String(param1);
      }
      
      override protected function init() : void
      {
         super.init();
         setMc("gameInterFace");
      }
      
      private function defaultYellowCol() : void
      {
         _yellowScore.textColor = 6634002;
      }
      
      public function get uiArr() : Array
      {
         return _uiArr;
      }
      
      public function setYellowPower(param1:int) : void
      {
         _yellowPower.text = String(param1);
      }
      
      internal function set currentLevel(param1:int) : void
      {
         _currentLevel.text = String(param1);
      }
      
      public function setYellowBomb(param1:int) : void
      {
         _yellowBomb.text = String(param1);
      }
      
      private function defaultBlueCol() : void
      {
         _blueScore.textColor = 6634002;
      }
      
      private function timeCountDownHandle(param1:Event) : void
      {
         this.removeEventListener("timeCountDown",timeCountDownHandle);
         _manager.game.control.addEngine(changeTimeCol);
         this.addEventListener("overTimeCountDown",overTimeCountDownHandle);
      }
      
      private function changeGreenCol() : void
      {
         if(_greenScore.textColor != 16711680)
         {
            _greenScore.textColor = 16711680;
         }
         else if(_greenScore.textColor == 16711680)
         {
            _greenScore.textColor = 16777215;
         }
      }
      
      public function setGreenScore(param1:int) : void
      {
         _greenScore.text = String(param1) + _scoreStr;
      }
      
      public function get defaultTextCol() : Array
      {
         return _defaultTextCol;
      }
      
      internal function set time(param1:String) : void
      {
         _time.text = param1;
      }
      
      public function get speedDataChange() : Array
      {
         return _speedDataChange;
      }
      
      public function setYellowLife(param1:int) : void
      {
         _yellowLife.text = String(param1);
      }
      
      public function setPinkBomb(param1:int) : void
      {
         _pinkBomb.text = String(param1);
      }
      
      private function changeTimeCol() : void
      {
         if(_time.textColor != 16711680)
         {
            _time.textColor = 16711680;
         }
         else if(_time.textColor == 16711680)
         {
            _time.textColor = 16777215;
         }
      }
      
      private function pauseHandle(param1:MouseEvent) : void
      {
         _manager.gamePause();
         _manager.soundManager.creatSound("menuPress");
      }
      
      public function setBlueSpeed(param1:Number) : void
      {
         _blueSpeed.text = String(param1);
      }
      
      public function setGreenPower(param1:int) : void
      {
         _greenPower.text = String(param1);
      }
      
      override protected function initView() : void
      {
         super.initView();
         _currentLevel = _mc.getChildByName("currentLevel") as TextField;
         _currentLevel.selectable = false;
         _totalLevel = _mc.getChildByName("totalLevel") as TextField;
         _totalLevel.selectable = false;
         _time = _mc.getChildByName("time") as TextField;
         _time.selectable = false;
         _pauseBtn = _mc.getChildByName("pause") as mySimpleButton;
         _blueInterFace = _mc.getChildByName("blueInterFace") as MovieClip;
         _blueLife = _blueInterFace.getChildByName("blueLife") as TextField;
         _blueLife.selectable = false;
         _blueBomb = _blueInterFace.getChildByName("blueBomb") as TextField;
         _blueBomb.selectable = false;
         _bluePower = _blueInterFace.getChildByName("bluePower") as TextField;
         _bluePower.selectable = false;
         _blueSpeed = _blueInterFace.getChildByName("blueSpeed") as TextField;
         _blueSpeed.selectable = false;
         _blueScore = _blueInterFace.getChildByName("blueScore") as TextField;
         _blueScore.selectable = false;
         _blueFaceMc = _blueInterFace.getChildByName("blueFaceMc") as MovieClip;
         _pinkInterFace = _mc.getChildByName("pinkInterFace") as MovieClip;
         _pinkLife = _pinkInterFace.getChildByName("pinkLife") as TextField;
         _pinkLife.selectable = false;
         _pinkBomb = _pinkInterFace.getChildByName("pinkBomb") as TextField;
         _pinkBomb.selectable = false;
         _pinkPower = _pinkInterFace.getChildByName("pinkPower") as TextField;
         _pinkPower.selectable = false;
         _pinkSpeed = _pinkInterFace.getChildByName("pinkSpeed") as TextField;
         _pinkSpeed.selectable = false;
         _pinkScore = _pinkInterFace.getChildByName("pinkScore") as TextField;
         _pinkScore.selectable = false;
         _pinkFaceMc = _pinkInterFace.getChildByName("pinkFaceMc") as MovieClip;
         _yellowInterFace = _mc.getChildByName("yellowInterFace") as MovieClip;
         _yellowLife = _yellowInterFace.getChildByName("yellowLife") as TextField;
         _yellowLife.selectable = false;
         _yellowBomb = _yellowInterFace.getChildByName("yellowBomb") as TextField;
         _yellowBomb.selectable = false;
         _yellowPower = _yellowInterFace.getChildByName("yellowPower") as TextField;
         _yellowPower.selectable = false;
         _yellowSpeed = _yellowInterFace.getChildByName("yellowSpeed") as TextField;
         _yellowSpeed.selectable = false;
         _yellowScore = _yellowInterFace.getChildByName("yellowScore") as TextField;
         _yellowScore.selectable = false;
         _yellowFaceMc = _yellowInterFace.getChildByName("yellowFaceMc") as MovieClip;
         _greenInterFace = _mc.getChildByName("greenInterFace") as MovieClip;
         _greenLife = _greenInterFace.getChildByName("greenLife") as TextField;
         _greenLife.selectable = false;
         _greenBomb = _greenInterFace.getChildByName("greenBomb") as TextField;
         _greenBomb.selectable = false;
         _greenPower = _greenInterFace.getChildByName("greenPower") as TextField;
         _greenPower.selectable = false;
         _greenSpeed = _greenInterFace.getChildByName("greenSpeed") as TextField;
         _greenSpeed.selectable = false;
         _greenScore = _greenInterFace.getChildByName("greenScore") as TextField;
         _greenScore.selectable = false;
         _greenFaceMc = _greenInterFace.getChildByName("greenFaceMc") as MovieClip;
         _pinkUi = _mc.getChildByName("pinkUi") as MovieClip;
         _pinkUi.stop();
         _blueUi = _mc.getChildByName("blueUi") as MovieClip;
         _blueUi.stop();
         _greenUi = _mc.getChildByName("greenUi") as MovieClip;
         _greenUi.stop();
         _yellowUi = _mc.getChildByName("yellowUi") as MovieClip;
         _yellowUi.stop();
         _uiArr = new Array(_blueUi,_pinkUi,_yellowUi,_greenUi);
         setFaceMc();
      }
      
      private function overTimeCountDownHandle(param1:Event) : void
      {
         this.removeEventListener("overTimeCountDown",overTimeCountDownHandle);
         _manager.game.control.minEngine(changeTimeCol);
      }
      
      override protected function initListener() : void
      {
         super.initListener();
         _pauseBtn.addEventListener(MouseEvent.MOUSE_DOWN,pauseHandle);
         this.addEventListener("timeCountDown",timeCountDownHandle);
      }
   }
}

