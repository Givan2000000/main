package actionSprite
{
   import actionSprite.mapData.Beach;
   import actionSprite.mapData.Center;
   import actionSprite.mapData.Disce;
   import actionSprite.mapData.Factory;
   import actionSprite.mapData.Mine;
   import actionSprite.mapData.Snow;
   import actionSprite.ui.GameInterFace;
   import actionSprite.ui.SoundManger;
   import actionSprite.ui.UiManager;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.utils.getDefinitionByName;
   
   public class Game
   {
      
      private var _mapLoadOverSurrogate:Function;
      
      private var _floorContainer:Sprite;
      
      private var _bgContainer:Sprite;
      
      private var _uiManager:UiManager;
      
      private var factory:Factory;
      
      private var _textColNum:int;
      
      private var _gameMode:String;
      
      private var _aiArr:Array;
      
      private var _control:Control;
      
      private var _gameTime:int;
      
      private var _playerArr:Array;
      
      private var _stageContainer:Stage;
      
      private var _currentLevels:int;
      
      private var mine:Mine;
      
      private var _excursionX:int;
      
      private var _excursionY:int;
      
      private var _allAttactRobot:Class;
      
      private var _pastTime:int;
      
      private var _robotFloorCol:Array;
      
      private var beach:Beach;
      
      private var _mapMaster:MapMaster;
      
      private var _aiLife:int;
      
      private var _playerNum:int;
      
      private var _propPoint:int;
      
      private var _gridWid:int;
      
      private var _frameRate:int;
      
      private var _gameDiff:String;
      
      private var _gameMainContainer:Sprite;
      
      private var disce:Disce;
      
      private var snow:Snow;
      
      private var center:Center;
      
      private var _personLife:int;
      
      private var _map:Map;
      
      private var _mapPropArr:Array;
      
      private var _deadRobotPlayer:Player;
      
      private var _gameEndSurrogate:Function;
      
      private var _endCartoon:GameEndCartoon;
      
      private var _commandArr:Array;
      
      private var _robotPosArr:Array;
      
      private var _aiAllowEatProp:Array;
      
      private var _randomActionNum:Number;
      
      private var _pastSecond:Number;
      
      private var _difficultPoint:Array;
      
      private var _aiAnswerTime:int;
      
      private var _boxPoint:int;
      
      private var _robotPoint:int;
      
      private var _interFace:GameInterFace;
      
      private var _displayArr:Array;
      
      private var _levelWinNum:int;
      
      private var _timeOutSurrogate:Function;
      
      private var _hitArr:Array;
      
      private var _robotArr:Array;
      
      public function Game(param1:UiManager)
      {
         super();
         _uiManager = param1;
         init();
      }
      
      internal function get mapMaster() : MapMaster
      {
         return _mapMaster;
      }
      
      private function robotReInit() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = int(_playerArr.length);
         _loc1_ = 0;
         while(_loc1_ < _loc2_)
         {
            if(_playerArr[_loc1_].life > 0)
            {
               _playerArr[_loc1_].rePersonRobot();
            }
            _loc1_++;
         }
         _loc3_ = int(_aiArr.length);
         _loc1_ = 0;
         while(_loc1_ < _loc3_)
         {
            _aiArr[_loc1_].reAIRobot();
            _loc1_++;
         }
      }
      
      public function overInit() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         _loc1_ = int(_commandArr.length);
         _loc2_ = 0;
         while(_loc2_ < _loc1_)
         {
            if(_commandArr[_loc2_] as Person)
            {
               _commandArr[_loc2_].pasueListener();
            }
            _loc2_++;
         }
         _control.stopEngine();
         _control = null;
         Rail.railArr = new Array();
      }
      
      private function ifRestrat() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         _loc1_ = int(_playerArr.length);
         _stageContainer.removeChild(_gameMainContainer);
         countRobotPoint(false);
         _loc3_ = 0;
         while(_loc3_ < _loc1_)
         {
            --_playerArr[_loc3_].life;
            if(_playerArr[_loc3_].life > 0)
            {
               _loc2_ = true;
            }
            _loc3_++;
         }
         if(_loc2_)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPScore(3);
            }
            else
            {
               _uiManager.onePScore(3);
            }
         }
         else if(_playerNum > 1)
         {
            _uiManager.twoPGameOver(_playerArr[0].totalPoint,_playerArr[1].totalPoint,1);
         }
         else
         {
            _uiManager.onePGameOver(_playerArr[0].totalPoint,1);
         }
      }
      
      public function get gameMainContainer() : Sprite
      {
         return _gameMainContainer;
      }
      
      private function init() : void
      {
         _gameMode = _uiManager.gameMode;
         _gameDiff = _uiManager.difficulty;
         switch(_gameMode)
         {
            case "arcade":
               _gameEndSurrogate = arcadeGameEnd;
               _timeOutSurrogate = arcadeTimeOut;
               _personLife = 3;
               _aiLife = 1;
               _allAttactRobot = PersonRobot;
               break;
            case "kill":
               _gameEndSurrogate = killGameEnd;
               _timeOutSurrogate = killTimeOut;
               _personLife = 3;
               _aiLife = 1;
               _allAttactRobot = AbstractRobot;
               _levelWinNum = 10;
               _textColNum = 8;
               break;
            case "collect":
               _gameEndSurrogate = collectGameEnd;
               _timeOutSurrogate = collectTimeOut;
               _personLife = 3;
               _aiLife = 1;
               _allAttactRobot = PersonRobot;
               _levelWinNum = 10;
               _textColNum = 8;
               break;
            case "color":
               _gameEndSurrogate = colorGameEnd;
               _timeOutSurrogate = colorTimeOut;
               _personLife = 3;
               _aiLife = 1;
               _allAttactRobot = PersonRobot;
               _levelWinNum = 50;
               _textColNum = 40;
               _robotFloorCol = new Array();
               _robotFloorCol.push(39423,16764159,16750848,3394560);
         }
         dataInit();
         displayInit();
         mapInit();
         _mapLoadOverSurrogate = firstMapLoadOver;
      }
      
      private function arcadeTimeOut() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         gamePause();
         overInit();
         _uiManager.soundManager.nullGameMusic();
         _uiManager.soundManager.creatLevelCompleteMusic();
         _loc3_ = 0;
         while(_loc3_ < robotArr.length)
         {
            if(_robotArr[_loc3_].command as Person)
            {
               _loc1_++;
            }
            else if(_robotArr[_loc3_].command as AI)
            {
               _loc2_++;
            }
            _loc3_++;
         }
         if(_playerNum > 1)
         {
            if(_loc1_ >= _loc2_)
            {
               _endCartoon = new GameEndCartoon(this,"winCartoon",ifNextLevel);
            }
            else
            {
               _endCartoon = new GameEndCartoon(this,"loseCartoon",ifRestrat);
            }
         }
         else
         {
            _endCartoon = new GameEndCartoon(this,"winCartoon",ifNextLevel);
         }
      }
      
      private function dataInit() : void
      {
         switch(_uiManager.difficulty)
         {
            case "easy":
               _gameTime = 180;
               _aiAllowEatProp = new Array(LauncherProp,CoinProp);
               if(this.gameMode == "arcade" || this.gameMode == "collect")
               {
                  _aiAnswerTime = 24;
                  _randomActionNum = 0.1;
               }
               else if(this.gameMode == "kill")
               {
                  _aiAnswerTime = 15;
                  _randomActionNum = 0.7;
               }
               else
               {
                  _aiAnswerTime = 20;
                  _randomActionNum = 0.2;
               }
               break;
            case "normal":
               _gameTime = 180;
               _aiAnswerTime = 15;
               _aiAllowEatProp = new Array(SpeedProp,NumProp,PowProp,NombrilProp,InvincibilityProp,CoinProp);
               _randomActionNum = 0.7;
               if(this.gameMode == "kill")
               {
                  _aiAnswerTime = 8;
                  _randomActionNum = 0.7;
               }
               else
               {
                  _aiAnswerTime = 15;
                  _randomActionNum = 0.7;
               }
               break;
            case "hard":
               _gameTime = 180;
               _aiAnswerTime = 8;
               _aiAllowEatProp = new Array(SpeedProp,NumProp,PowProp,LauncherProp,ThrowerProp,LaserGunProp,ShotgunProp,TelecontrolProp,MineProp,InvincibilityProp,NombrilProp,BulldozerProp,CarProp,FrogProp,CoinProp);
               _randomActionNum = 1;
         }
         chooseVehicle();
         _robotPosArr = new Array(new Array(1,1),new Array(15,1),new Array(1,13),new Array(15,13));
         _gridWid = 30;
         _frameRate = 40;
         _difficultPoint = new Array();
         _difficultPoint["easy"] = 1000;
         _difficultPoint["normal"] = 2000;
         _difficultPoint["hard"] = 3000;
         _excursionX = 100;
         _excursionY = 10;
         _control = new Control();
         mine = null;
         snow = null;
         beach = null;
         factory = null;
         disce = null;
         center = null;
         _map = new Map(this);
         _hitArr = new Array();
         _displayArr = new Array();
         _robotArr = new Array();
         _commandArr = new Array();
         _playerNum = _uiManager.playerNum;
         _playerArr = new Array();
         _aiArr = new Array();
         _pastTime = 0;
         _currentLevels = 1;
         _propPoint = 100;
         _boxPoint = 10;
         _robotPoint = 100;
      }
      
      private function chooseVehicle() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:Class = null;
         mapPropInit();
         if(_gameMode != "kill")
         {
            if(_uiManager.stages == "Disce")
            {
               _loc1_ = new Array(BulldozerProp,CarProp);
            }
            else
            {
               _loc1_ = new Array(BulldozerProp,CarProp,FrogProp);
            }
            _loc2_ = 0;
            while(_loc2_ < 2)
            {
               _loc3_ = _loc1_[Math.floor(Math.random() * _loc1_.length)];
               _mapPropArr.push(_loc3_);
               _loc1_.splice(_loc1_.indexOf(_loc3_),1);
               _loc2_++;
            }
         }
      }
      
      internal function get commandArr() : Array
      {
         return _commandArr;
      }
      
      internal function get gameDiff() : String
      {
         return _gameDiff;
      }
      
      private function reMapLoadOver() : void
      {
         _uiManager.reStartHandle();
         _interFace = _uiManager.gameInterFace();
         _uiManager.currentLevel = _currentLevels;
         robotReInit();
         _control.addEngine(countTime);
      }
      
      private function killTimeOut() : void
      {
         overInit();
         _uiManager.soundManager.nullGameMusic();
         _uiManager.soundManager.creatLevelFailedMusic();
         _endCartoon = new GameEndCartoon(this,"timeUpCartoon",ifKillWin);
      }
      
      public function get propPoint() : int
      {
         return _propPoint;
      }
      
      internal function get stageContainer() : Stage
      {
         return _stageContainer;
      }
      
      public function gamePause() : void
      {
         var _loc1_:int = 0;
         _control.pauseGame = true;
         _loc1_ = 0;
         while(_loc1_ < robotArr.length)
         {
            robotArr[_loc1_].robotPause();
            _loc1_++;
         }
         _uiManager.soundManager.pauseGameMusic();
      }
      
      private function dataReInit() : void
      {
         var _loc1_:int = 0;
         var _loc2_:* = 0;
         var _loc3_:int = 0;
         _map = new Map(this);
         _hitArr = new Array();
         _robotArr = new Array();
         _control = new Control();
         _displayArr = new Array();
         _loc1_ = int(_commandArr.length);
         _loc2_ = 0;
         while(_loc2_ < _loc1_)
         {
            if(_commandArr[_loc2_] as AI)
            {
               _commandArr.splice(_loc2_,1);
               _loc2_--;
            }
            else if(_commandArr[_loc2_] as Person)
            {
               _commandArr[_loc2_].startListener();
            }
            _loc2_++;
         }
         _loc3_ = int(_playerArr.length);
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _playerArr[_loc2_].clearPoint();
            _loc2_++;
         }
         _loc3_ = int(_aiArr.length);
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _aiArr[_loc2_].clearPoint();
            _loc2_++;
         }
         _pastTime = 0;
         chooseVehicle();
      }
      
      internal function get mapPropArr() : Array
      {
         return _mapPropArr;
      }
      
      public function get robotFloorCol() : Array
      {
         return _robotFloorCol;
      }
      
      public function get allAttactRobot() : Class
      {
         return _allAttactRobot;
      }
      
      public function get playerNum() : int
      {
         return _playerNum;
      }
      
      private function displayReInit() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         _gameMainContainer = new Sprite();
         _stageContainer.addChildAt(_gameMainContainer,0);
         _bgContainer = new Sprite();
         _gameMainContainer.addChildAt(_bgContainer,0);
         _floorContainer = new Sprite();
         _gameMainContainer.addChildAt(_floorContainer,1);
         _loc1_ = 0;
         while(_loc1_ < _map.mapHei)
         {
            _loc2_ = new Sprite();
            _displayArr.push(_loc2_);
            _gameMainContainer.addChildAt(_loc2_,_loc1_ + 2);
            _loc3_ = new Sprite();
            _loc4_ = new Sprite();
            _loc5_ = new Sprite();
            _loc6_ = new Sprite();
            _loc2_.addChildAt(_loc6_,0);
            _loc2_.addChildAt(_loc4_,1);
            _loc2_.addChildAt(_loc5_,2);
            _loc2_.addChildAt(_loc3_,3);
            _loc1_++;
         }
      }
      
      public function get robotPoint() : int
      {
         return _robotPoint;
      }
      
      public function get currentLevels() : int
      {
         return _currentLevels;
      }
      
      private function killGameEnd() : void
      {
         if(_deadRobotPlayer.command as AI)
         {
            _deadRobotPlayer.reAIRobot();
         }
         else
         {
            _deadRobotPlayer.rePersonRobot();
         }
      }
      
      public function overDisplay() : void
      {
         _stageContainer.removeChild(_gameMainContainer);
      }
      
      private function ifCollectWin() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         _loc1_ = int(_playerArr.length);
         _loc2_ = int(_aiArr.length);
         _stageContainer.removeChild(_gameMainContainer);
         _loc5_ = 0;
         loop0:
         while(_loc5_ < _loc1_)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_)
            {
               if(_aiArr[_loc6_].coinNum > _playerArr[_loc5_].coinNum)
               {
                  _loc3_ = false;
                  _loc5_++;
                  continue loop0;
               }
               _loc6_++;
            }
            _loc3_ = true;
            break;
         }
         if(_loc3_)
         {
            countRobotPoint(true);
            if(_currentLevels < _uiManager.levels)
            {
               if(_playerNum > 1)
               {
                  _uiManager.twoPKill(1,2);
               }
               else
               {
                  _uiManager.onePKill(1,2);
               }
               _currentLevels += 1;
               return;
            }
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(2,2);
            }
            else
            {
               _uiManager.onePKill(2,2);
            }
            return;
         }
         countRobotPoint(false);
         _loc5_ = 0;
         while(_loc5_ < _loc1_)
         {
            --_playerArr[_loc5_].life;
            if(_playerArr[_loc5_].life > 0)
            {
               _loc4_ = true;
            }
            _loc5_++;
         }
         if(_loc4_)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(3,2);
            }
            else
            {
               _uiManager.onePKill(3,2);
            }
         }
         else if(_playerNum > 1)
         {
            _uiManager.twoPGameOver(_playerArr[0].totalPoint,_playerArr[1].totalPoint,1);
         }
         else
         {
            _uiManager.onePGameOver(_playerArr[0].totalPoint,1);
         }
      }
      
      private function arcadeGameEnd() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc1_ = int(_robotArr.length);
         _loc4_ = 0;
         while(_loc4_ < _loc1_)
         {
            if(_robotArr[_loc4_] as PersonRobot)
            {
               _loc2_++;
            }
            else if(_robotArr[_loc4_] as AIRobot)
            {
               _loc3_++;
            }
            _loc4_++;
         }
         if(_loc2_ == 0)
         {
            overInit();
            _uiManager.soundManager.nullGameMusic();
            _uiManager.soundManager.creatLevelFailedMusic();
            _endCartoon = new GameEndCartoon(this,"loseCartoon",ifRestrat);
            return;
         }
         if(_loc3_ == 0)
         {
            overInit();
            _uiManager.soundManager.nullGameMusic();
            _uiManager.soundManager.creatLevelCompleteMusic();
            _endCartoon = new GameEndCartoon(this,"winCartoon",ifNextLevel);
         }
      }
      
      public function get control() : Control
      {
         return _control;
      }
      
      public function get frameRate() : int
      {
         return _frameRate;
      }
      
      private function killFalse() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         var _loc4_:int = 0;
         overInit();
         _stageContainer.removeChild(_gameMainContainer);
         countRobotPoint(false);
         switch(gameMode)
         {
            case "kill":
               _loc1_ = 1;
               break;
            case "collect":
               _loc1_ = 2;
               break;
            case "color":
               _loc1_ = 3;
         }
         _loc2_ = int(_playerArr.length);
         _loc4_ = 0;
         while(_loc4_ < _loc2_)
         {
            --_playerArr[_loc4_].life;
            if(_playerArr[_loc4_].life > 0)
            {
               _loc3_ = true;
            }
            _loc4_++;
         }
         if(_loc3_)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(3,_loc1_);
            }
            else
            {
               _uiManager.onePKill(3,_loc1_);
            }
         }
         else if(_playerNum > 1)
         {
            _uiManager.twoPGameOver(_playerArr[0].totalPoint,_playerArr[1].totalPoint,1);
         }
         else
         {
            _uiManager.onePGameOver(_playerArr[0].totalPoint,1);
         }
      }
      
      internal function get interFace() : GameInterFace
      {
         return _interFace;
      }
      
      internal function judgeGameWin(param1:Player) : void
      {
         if(gameMode != "arcade")
         {
            if(param1.levelPoint == _levelWinNum)
            {
               gamePause();
               if(param1.command as Person)
               {
                  _uiManager.soundManager.nullGameMusic();
                  _uiManager.soundManager.creatLevelCompleteMusic();
                  _endCartoon = new GameEndCartoon(this,"winCartoon",killWin);
               }
               else
               {
                  _uiManager.soundManager.nullGameMusic();
                  _uiManager.soundManager.creatLevelFailedMusic();
                  _endCartoon = new GameEndCartoon(this,"loseCartoon",killFalse);
               }
            }
         }
      }
      
      internal function get textColNum() : int
      {
         return _textColNum;
      }
      
      internal function get robotPosArr() : Array
      {
         return _robotPosArr;
      }
      
      private function colorTimeOut() : void
      {
         overInit();
         _uiManager.soundManager.nullGameMusic();
         _uiManager.soundManager.creatLevelFailedMusic();
         _endCartoon = new GameEndCartoon(this,"timeUpCartoon",ifColorWin);
      }
      
      public function get boxPoint() : int
      {
         return _boxPoint;
      }
      
      private function firstMapLoadOver() : void
      {
         _uiManager.firstStartHandle();
         _interFace = _uiManager.gameInterFace();
         _uiManager.currentLevel = _currentLevels;
         robotInit();
         _control.addEngine(countTime);
      }
      
      public function gameUnPause() : void
      {
         var _loc1_:int = 0;
         _control.pauseGame = false;
         _loc1_ = 0;
         while(_loc1_ < robotArr.length)
         {
            robotArr[_loc1_].robotUnPause();
            _loc1_++;
         }
         _uiManager.soundManager.restartGameMusic();
      }
      
      private function mapInit() : void
      {
         var _loc1_:String = null;
         var _loc2_:Class = null;
         _mapMaster = new MapMaster(this);
         _mapMaster.propArr = _mapPropArr;
         _loc1_ = "actionSprite.mapData." + _uiManager.stages;
         _loc2_ = getDefinitionByName(_loc1_) as Class;
         new _loc2_(mapMaster,this);
      }
      
      public function gameReInit() : void
      {
         dataReInit();
         displayReInit();
         mapInit();
         _mapLoadOverSurrogate = reMapLoadOver;
      }
      
      private function mapPropInit() : void
      {
         _mapPropArr = new Array();
         switch(_gameMode)
         {
            case "arcade":
               _mapPropArr.push(PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,PowProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,NumProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,SpeedProp,BombShoes,BombShoes,BombShoes,BombShoes,BombShoes,BombShoes,BombShoes,BombShoes,NombrilProp,InvincibilityProp,LifeProp,SinkerProp,SinkerProp,LauncherProp,ThrowerProp,ThrowerProp,LaserGunProp,LaserGunProp,ShotgunProp,ShotgunProp,TelecontrolProp,MineProp);
               break;
            case "kill":
               _mapPropArr.push(LauncherProp,LauncherProp,ThrowerProp,ThrowerProp,ThrowerProp,LaserGunProp,LaserGunProp,LaserGunProp,ShotgunProp,ShotgunProp,ShotgunProp,TelecontrolProp,TelecontrolProp,MineProp,MineProp,InvincibilityProp);
               break;
            case "collect":
               _mapPropArr.push(PowProp,PowProp,PowProp,PowProp,PowProp,NumProp,NumProp,NumProp,NumProp,NumProp,SpeedProp,SpeedProp,BombShoes,BombShoes,NombrilProp,InvincibilityProp,SinkerProp,LauncherProp,ThrowerProp,LaserGunProp,ShotgunProp,TelecontrolProp,MineProp);
               break;
            case "color":
               _mapPropArr.push(PowProp,PowProp,PowProp,PowProp,PowProp,NumProp,NumProp,NumProp,NumProp,NumProp,SpeedProp,SpeedProp,BombShoes,BombShoes,NombrilProp,InvincibilityProp,SinkerProp,LauncherProp,ThrowerProp,LaserGunProp,ShotgunProp,TelecontrolProp,MineProp);
         }
      }
      
      private function countTime() : void
      {
         var _loc1_:Number = NaN;
         _loc1_ = new Date().getSeconds();
         if(_loc1_ != _pastSecond)
         {
            _pastTime += 1;
         }
         _pastSecond = _loc1_;
         _uiManager.setGameTime(String(_gameTime - _pastTime));
         if(_gameTime - _pastTime < 10)
         {
            _interFace.dispatchEvent(new Event("timeCountDown"));
         }
         if(_pastTime >= _gameTime)
         {
            _interFace.dispatchEvent(new Event("overTimeCountDown"));
            _timeOutSurrogate();
         }
      }
      
      public function resetKey() : void
      {
         var _loc1_:Person = null;
         var _loc2_:Person = null;
         var _loc3_:Person = null;
         var _loc4_:Person = null;
         _loc1_ = Person(_playerArr[0].command);
         if(_playerNum > 1)
         {
            _loc2_ = Person(_playerArr[1].command);
            _loc2_.bombKey = _uiManager.uiHowToPlay.twoPTwoBombDate;
            _loc2_.leftKey = _uiManager.uiHowToPlay.twoPTwoLeftDate;
            _loc2_.rightKey = _uiManager.uiHowToPlay.twoPTwoRightDate;
            _loc2_.upKey = _uiManager.uiHowToPlay.twoPTwoUpDate;
            _loc2_.downKey = _uiManager.uiHowToPlay.twoPTwoDownDate;
            _loc1_.bombKey = _uiManager.uiHowToPlay.twoPOneBombDate;
            _loc1_.leftKey = _uiManager.uiHowToPlay.twoPOneLeftDate;
            _loc1_.rightKey = _uiManager.uiHowToPlay.twoPOneRightDate;
            _loc1_.upKey = _uiManager.uiHowToPlay.twoPOneUpDate;
            _loc1_.downKey = _uiManager.uiHowToPlay.twoPOneDownDate;
            if(_playerNum >= 3 && _playerArr.length > 2)
            {
               _loc3_ = Person(_playerArr[2].command);
               _loc3_.upKey = 73;
               _loc3_.downKey = 75;
               _loc3_.leftKey = 74;
               _loc3_.rightKey = 76;
               _loc3_.bombKey = 79;
            }
            if(_playerNum >= 4 && _playerArr.length > 3)
            {
               _loc4_ = Person(_playerArr[3].command);
               _loc4_.upKey = 84;
               _loc4_.downKey = 71;
               _loc4_.leftKey = 70;
               _loc4_.rightKey = 72;
               _loc4_.bombKey = 82;
            }
         }
         else
         {
            _loc1_.bombKey = _uiManager.uiHowToPlay.onePOneBombDate;
            _loc1_.leftKey = _uiManager.uiHowToPlay.onePOneLeftDate;
            _loc1_.rightKey = _uiManager.uiHowToPlay.onePOneRightDate;
            _loc1_.upKey = _uiManager.uiHowToPlay.onePOneUpDate;
            _loc1_.downKey = _uiManager.uiHowToPlay.onePOneDownDate;
         }
         _uiManager.deleUiHowToPlay();
      }
      
      private function robotInit() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:Player = null;
         var _loc5_:Array = null;
         var _loc6_:* = 0;
         var _loc7_:int = 0;
         var _loc8_:Player = null;
         var _loc9_:Player = null;
         var _loc10_:Array = null;
         var _loc11_:int = 0;
         var _loc12_:Player = null;
         _uiManager.threePRobot = -1;
         _uiManager.fourPRobot = -1;
         _loc1_ = 0;
         _loc2_ = _uiManager.onePRobot;
         _loc3_ = _uiManager.twoPRobot;
         _loc4_ = new Player(this,new Array(),_uiManager.difficulty);
         _loc4_.initLife = _personLife;
         _loc4_.addPerson(_loc2_,_robotPosArr[_loc1_]);
         _playerArr.push(_loc4_);
         _loc1_ += 1;
         if(_loc3_ != -1)
         {
            _loc3_ = _uiManager.twoPRobot;
            _loc8_ = new Player(this,new Array(),_uiManager.difficulty);
            _loc8_.initLife = _personLife;
            _loc8_.addPerson(_loc3_,_robotPosArr[_loc1_]);
            _playerArr.push(_loc8_);
            _loc1_ += 1;
         }
         if(_playerNum >= 3)
         {
            _loc10_ = new Array(0,1,2,3);
            _loc11_ = 0;
            while(_loc11_ < _loc10_.length)
            {
               if(_loc10_[_loc11_] == _loc2_ || _loc10_[_loc11_] == _loc3_)
               {
                  _loc10_.splice(_loc11_,1);
                  _loc11_--;
               }
               _loc11_++;
            }
            _loc11_ = 0;
            while(_loc11_ < _playerNum - 2 && _loc11_ < _loc10_.length)
            {
               _loc12_ = new Player(this,new Array(),_uiManager.difficulty);
               _loc12_.initLife = _personLife;
               _loc12_.addPerson(_loc10_[_loc11_],_robotPosArr[_loc1_]);
               _playerArr.push(_loc12_);
               if(_loc11_ == 0)
               {
                  _uiManager.threePRobot = _loc10_[_loc11_];
               }
               else
               {
                  _uiManager.fourPRobot = _loc10_[_loc11_];
               }
               _loc1_ += 1;
               _loc11_++;
            }
         }
         resetKey();
         _loc5_ = new Array(0,1,2,3);
         _loc6_ = 0;
         while(_loc6_ < 4)
         {
            if(_loc5_[_loc6_] == _loc3_ || _loc5_[_loc6_] == _loc2_ || _loc5_[_loc6_] == _uiManager.threePRobot || _loc5_[_loc6_] == _uiManager.fourPRobot)
            {
               _loc5_.splice(_loc6_,1);
               _loc6_--;
            }
            _loc6_++;
         }
         _loc7_ = _uiManager.enemiesNum;
         _loc6_ = 0;
         while(_loc6_ < _loc7_)
         {
            _loc9_ = new Player(this,_aiAllowEatProp,_uiManager.difficulty,_randomActionNum,_aiAnswerTime);
            _loc9_.initLife = _aiLife;
            _loc9_.addAI(_loc5_[_loc6_],_robotPosArr[_loc1_]);
            _loc1_ += 1;
            _aiArr.push(_loc9_);
            _loc6_++;
         }
      }
      
      private function killWin() : void
      {
         var _loc1_:int = 0;
         overInit();
         _stageContainer.removeChild(_gameMainContainer);
         countRobotPoint(true);
         switch(gameMode)
         {
            case "kill":
               _loc1_ = 1;
               break;
            case "collect":
               _loc1_ = 2;
               break;
            case "color":
               _loc1_ = 3;
         }
         if(_currentLevels < _uiManager.levels)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(1,_loc1_);
            }
            else
            {
               _uiManager.onePKill(1,_loc1_);
            }
            _currentLevels += 1;
            return;
         }
         if(_playerNum > 1)
         {
            _uiManager.twoPKill(2,_loc1_);
         }
         else
         {
            _uiManager.onePKill(2,_loc1_);
         }
      }
      
      public function get soundManager() : SoundManger
      {
         return _uiManager.soundManager;
      }
      
      private function colorGameEnd() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         killGameEnd();
         _loc1_ = 0;
         while(_loc1_ < _map.mapWid)
         {
            _loc2_ = 0;
            while(_loc2_ < _map.mapHei)
            {
               if(_map.getPlayer(_loc1_,_loc2_) == _deadRobotPlayer)
               {
                  _map.clearColor(_loc1_,_loc2_);
               }
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function get robotArr() : Array
      {
         return _robotArr;
      }
      
      public function get gridWid() : int
      {
         return _gridWid;
      }
      
      private function ifColorWin() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         _loc1_ = int(_playerArr.length);
         _loc2_ = int(_aiArr.length);
         _stageContainer.removeChild(_gameMainContainer);
         _loc5_ = 0;
         loop0:
         while(_loc5_ < _loc1_)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_)
            {
               if(_aiArr[_loc6_].colorNum > _playerArr[_loc5_].colorNum)
               {
                  _loc3_ = false;
                  _loc5_++;
                  continue loop0;
               }
               _loc6_++;
            }
            _loc3_ = true;
            break;
         }
         if(_loc3_)
         {
            countRobotPoint(true);
            if(_currentLevels < _uiManager.levels)
            {
               if(_playerNum > 1)
               {
                  _uiManager.twoPKill(1,3);
               }
               else
               {
                  _uiManager.onePKill(1,3);
               }
               _currentLevels += 1;
               return;
            }
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(2,3);
            }
            else
            {
               _uiManager.onePKill(2,3);
            }
            return;
         }
         countRobotPoint(false);
         _loc5_ = 0;
         while(_loc5_ < _loc1_)
         {
            --_playerArr[_loc5_].life;
            if(_playerArr[_loc5_].life > 0)
            {
               _loc4_ = true;
            }
            _loc5_++;
         }
         if(_loc4_)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(3,3);
            }
            else
            {
               _uiManager.onePKill(3,3);
            }
         }
         else if(_playerNum > 1)
         {
            _uiManager.twoPGameOver(_playerArr[0].totalPoint,_playerArr[1].totalPoint,1);
         }
         else
         {
            _uiManager.onePGameOver(_playerArr[0].totalPoint,1);
         }
      }
      
      private function collectTimeOut() : void
      {
         overInit();
         _uiManager.soundManager.nullGameMusic();
         _uiManager.soundManager.creatLevelFailedMusic();
         _endCartoon = new GameEndCartoon(this,"timeUpCartoon",ifCollectWin);
      }
      
      internal function mapLoadComplete() : void
      {
         _mapLoadOverSurrogate();
      }
      
      public function get playerArr() : Array
      {
         return _playerArr;
      }
      
      private function ifKillWin() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         _loc1_ = int(_playerArr.length);
         _loc2_ = int(_aiArr.length);
         _stageContainer.removeChild(_gameMainContainer);
         _loc5_ = 0;
         loop0:
         while(_loc5_ < _loc1_)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_)
            {
               if(_aiArr[_loc6_].killNum > _playerArr[_loc5_].killNum)
               {
                  _loc3_ = false;
                  _loc5_++;
                  continue loop0;
               }
               _loc6_++;
            }
            _loc3_ = true;
            break;
         }
         if(_loc3_)
         {
            countRobotPoint(true);
            if(_currentLevels < _uiManager.levels)
            {
               if(_playerNum > 1)
               {
                  _uiManager.twoPKill(1,1);
               }
               else
               {
                  _uiManager.onePKill(1,1);
               }
               _currentLevels += 1;
               return;
            }
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(2,1);
            }
            else
            {
               _uiManager.onePKill(2,1);
            }
            return;
         }
         countRobotPoint(false);
         _loc5_ = 0;
         while(_loc5_ < _loc1_)
         {
            --_playerArr[_loc5_].life;
            if(_playerArr[_loc5_].life > 0)
            {
               _loc4_ = true;
            }
            _loc5_++;
         }
         if(_loc4_)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPKill(3,1);
            }
            else
            {
               _uiManager.onePKill(3,1);
            }
         }
         else if(_playerNum > 1)
         {
            _uiManager.twoPGameOver(_playerArr[0].totalPoint,_playerArr[1].totalPoint,1);
         }
         else
         {
            _uiManager.onePGameOver(_playerArr[0].totalPoint,1);
         }
      }
      
      public function countRobotPoint(param1:Boolean) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = int(_playerArr.length);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            if(gameMode == "arcade")
            {
               if(param1)
               {
                  _playerArr[_loc3_].timePoint = (_gameTime - _pastTime) * 10;
                  _playerArr[_loc3_].diffiPoint = _difficultPoint[_uiManager.difficulty];
                  _playerArr[_loc3_].levelPoint += _playerArr[_loc3_].diffiPoint + _playerArr[_loc3_].timePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
               else
               {
                  _playerArr[_loc3_].timePoint = 0;
                  _playerArr[_loc3_].diffiPoint = 0;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
            }
            else if(gameMode == "kill")
            {
               if(param1)
               {
                  _playerArr[_loc3_].killModePoint = _playerArr[_loc3_].killNum * 100;
                  _playerArr[_loc3_].timePoint = (_gameTime - _pastTime) * 10;
                  _playerArr[_loc3_].diffiPoint = _difficultPoint[_uiManager.difficulty];
                  _playerArr[_loc3_].levelPoint = _playerArr[_loc3_].diffiPoint + _playerArr[_loc3_].timePoint + _playerArr[_loc3_].killModePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
               else
               {
                  _playerArr[_loc3_].killModePoint = _playerArr[_loc3_].killNum * 100;
                  _playerArr[_loc3_].levelPoint = _playerArr[_loc3_].killModePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
            }
            else if(gameMode == "collect")
            {
               if(param1)
               {
                  _playerArr[_loc3_].coinModePoint = _playerArr[_loc3_].coinNum * 50;
                  _playerArr[_loc3_].timePoint = (_gameTime - _pastTime) * 10;
                  _playerArr[_loc3_].diffiPoint = _difficultPoint[_uiManager.difficulty];
                  _playerArr[_loc3_].levelPoint = _playerArr[_loc3_].diffiPoint + _playerArr[_loc3_].timePoint + _playerArr[_loc3_].coinModePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
               else
               {
                  _playerArr[_loc3_].coinModePoint = _playerArr[_loc3_].coinNum * 50;
                  _playerArr[_loc3_].levelPoint = _playerArr[_loc3_].coinModePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
            }
            else if(gameMode == "color")
            {
               if(param1)
               {
                  _playerArr[_loc3_].colorModePoint = _playerArr[_loc3_].colorNum * 10;
                  _playerArr[_loc3_].timePoint = (_gameTime - _pastTime) * 10;
                  _playerArr[_loc3_].diffiPoint = _difficultPoint[_uiManager.difficulty];
                  _playerArr[_loc3_].levelPoint = _playerArr[_loc3_].diffiPoint + _playerArr[_loc3_].timePoint + _playerArr[_loc3_].colorModePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
               else
               {
                  _playerArr[_loc3_].colorModePoint = _playerArr[_loc3_].colorNum * 10;
                  _playerArr[_loc3_].levelPoint = _playerArr[_loc3_].colorModePoint;
                  _playerArr[_loc3_].totalPoint += _playerArr[_loc3_].levelPoint;
               }
            }
            _loc3_++;
         }
      }
      
      public function addhitArr(param1:AbstractItem) : void
      {
         _hitArr.push(param1);
      }
      
      internal function get bgContainer() : Sprite
      {
         return _bgContainer;
      }
      
      public function get excursionX() : int
      {
         return _excursionX;
      }
      
      public function get excursionY() : int
      {
         return _excursionY;
      }
      
      private function ifNextLevel() : void
      {
         countRobotPoint(true);
         _stageContainer.removeChild(_gameMainContainer);
         if(_currentLevels < _uiManager.levels)
         {
            if(_playerNum > 1)
            {
               _uiManager.twoPScore(1);
            }
            else
            {
               _uiManager.onePScore(1);
            }
            _currentLevels += 1;
         }
         else if(_playerNum > 1)
         {
            _uiManager.twoPScore(2);
         }
         else
         {
            _uiManager.onePScore(2);
         }
      }
      
      internal function deleRobot(param1:AbstractRobot) : void
      {
         var _loc2_:int = 0;
         _loc2_ = _robotArr.lastIndexOf(param1);
         _robotArr[_loc2_];
         _robotArr.splice(_loc2_,1);
         _deadRobotPlayer = param1.player;
         if(_gameMode == "arcade")
         {
            _interFace.uiArr[param1.robotNum].gotoAndStop(4);
         }
         _gameEndSurrogate();
      }
      
      public function get mapSite() : Map
      {
         return _map;
      }
      
      public function get hitArr() : Array
      {
         return _hitArr;
      }
      
      public function get gameMode() : String
      {
         return _gameMode;
      }
      
      internal function getDisArr(param1:int) : Sprite
      {
         return _displayArr[param1];
      }
      
      private function displayInit() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Sprite = null;
         var _loc3_:Sprite = null;
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc6_:Sprite = null;
         _stageContainer = _uiManager.stageContainer;
         _gameMainContainer = new Sprite();
         _stageContainer.addChildAt(_gameMainContainer,0);
         _bgContainer = new Sprite();
         _gameMainContainer.addChildAt(_bgContainer,0);
         _floorContainer = new Sprite();
         _gameMainContainer.addChildAt(_floorContainer,1);
         _loc1_ = 0;
         while(_loc1_ < _map.mapHei)
         {
            _loc2_ = new Sprite();
            _displayArr.push(_loc2_);
            _gameMainContainer.addChildAt(_loc2_,_loc1_ + 2);
            _loc3_ = new Sprite();
            _loc4_ = new Sprite();
            _loc5_ = new Sprite();
            _loc6_ = new Sprite();
            _loc2_.addChildAt(_loc6_,0);
            _loc2_.addChildAt(_loc4_,1);
            _loc2_.addChildAt(_loc5_,2);
            _loc2_.addChildAt(_loc3_,3);
            _loc1_++;
         }
      }
      
      internal function get floorContainer() : Sprite
      {
         return _floorContainer;
      }
      
      private function collectGameEnd() : void
      {
         killGameEnd();
      }
   }
}

