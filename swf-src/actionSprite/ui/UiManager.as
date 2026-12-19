package actionSprite.ui
{
   import actionSprite.FRateLimiter;
   import actionSprite.Game;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.geom.Matrix;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.utils.getDefinitionByName;
   
   public class UiManager extends Sprite
   {
      
      private static var _buttonLanguageNum:int;
      
      private var _uiLoadingMap:LoadingMap;
      
      private var _gameMode:String;
      
      private var _uiOnePScore:OnePScore;
      
      private var _stages:String;
      
      private var _uiScoreList:ScoreList;
      
      private var _onePRobot:int;
      
      private var _linksNum:int;
      
      private var _uiContainer:Sprite;
      
      private var _levels:int;
      
      private var _uiHowToPlay:HowToPlay;
      
      private var _game:Game;
      
      private var _pauseHelp:PauseHelp;
      
      private var _uiGameSettings:GameSettings;
      
      private var _uiGameInterFace:GameInterFace;
      
      private var _uiTwoGameOver:TwoPGameOver;
      
      private var _enemiesNum:int;
      
      private var _gameLostStages:String;
      
      private var _uiOneGameOver:OnePGameOver;
      
      private var _stageContainer:Stage;
      
      private var _uiTwoPKill:TwoPKill;
      
      private var _difficulty:String;
      
      private var _playerNum:int;
      
      private var _playerChosStage:String;
      
      private var _uiTwoPScore:TwoPScore;
      
      private var _uiOnePKill:OnePKill;
      
      private var _bgMc:MovieClip;
      
      private var _uiGameStart:GameStart;
      
      private var _quality:String;
      
      private var _twoPRobot:int;
      
      private var _threePRobot:int = -1;
      
      private var _fourPRobot:int = -1;
      
      private var _uiCharacterSelect:CharacterSelect;
      
      private var _stageArr:Array;
      
      private var _uiCredits:Credits;
      
      private var _soundManger:SoundManger;
      
      public static var hdScale:Number = 3;
      
      public function UiManager(param1:Stage)
      {
         var _hd:Number = NaN;
         super();
         _stageContainer = param1;
         _hd = Number(param1.loaderInfo.parameters.hd);
         if(_hd >= 1 && _hd <= 4)
         {
            hdScale = _hd;
         }
         init();
      }
      
      public static function get buttonLanguageNum() : int
      {
         return _buttonLanguageNum;
      }
      
      public function onePScore(param1:int) : void
      {
         _stageContainer.addChildAt(_bgMc,0);
         _uiGameInterFace.display = false;
         _uiGameInterFace = null;
         _uiOnePScore = new OnePScore(this,param1);
         _uiOnePScore.box = _game.playerArr[0].boxPoint;
         _uiOnePScore.item = _game.playerArr[0].itemPoint;
         _uiOnePScore.kill = _game.playerArr[0].killPoint;
         _uiOnePScore.time = _game.playerArr[0].timePoint;
         _uiOnePScore.difficulity = _game.playerArr[0].diffiPoint;
         _uiOnePScore.level = _game.playerArr[0].levelPoint;
         _uiOnePScore.total = _game.playerArr[0].totalPoint;
      }
      
      internal function set gameLostStages(param1:String) : void
      {
         _gameLostStages = param1;
      }
      
      internal function scoreList() : void
      {
         if(_uiGameStart != null)
         {
            _uiGameStart.display = false;
         }
         else if(_playerNum > 1)
         {
            _uiTwoGameOver.display = false;
            _uiTwoGameOver.deleFallSnowCartoon();
            _uiTwoGameOver = null;
         }
         else
         {
            _uiOneGameOver.display = false;
            _uiOneGameOver.deleFallSnowCartoon();
            _uiOneGameOver = null;
         }
         _uiScoreList = new ScoreList(this);
      }
      
      internal function pauseHelp() : void
      {
         _pauseHelp = new PauseHelp(this);
      }
      
      protected function setBg() : void
      {
         var _loc1_:Class = null;
         var _loc2_:MovieClip = null;
         _loc1_ = getDefinitionByName("uiBg") as Class;
         _loc2_ = MovieClip(new _loc1_());
         _bgMc = _loc2_;
         _stageContainer.addChildAt(_bgMc,0);
      }
      
      public function get uiContainer() : Sprite
      {
         return _uiContainer;
      }
      
      public function setGameTime(param1:String) : void
      {
         _uiGameInterFace.time = param1;
      }
      
      public function firstStartHandle() : void
      {
         _stageContainer.removeChild(_bgMc);
         _uiLoadingMap.display = false;
         _uiLoadingMap = null;
         _soundManger.creatGameMusic();
      }
      
      public function set stages(param1:String) : void
      {
         _stages = param1;
      }
      
      public function deleUiHowToPlay() : void
      {
         _uiHowToPlay = null;
      }
      
      private function loadingMap() : void
      {
         _uiLoadingMap = new LoadingMap(this);
      }
      
      public function get uiHowToPlay() : HowToPlay
      {
         return _uiHowToPlay;
      }
      
      public function set towPRobot(param1:int) : void
      {
         trace("<---------------------------------towPRobot被改变---------------------------------------->:" + param1);
         _twoPRobot = param1;
      }
      
      public function onePGameOver(param1:int, param2:int) : void
      {
         _stageContainer.addChildAt(_bgMc,0);
         _uiGameInterFace.display = false;
         _uiGameInterFace = null;
         _uiOneGameOver = new OnePGameOver(this,param1,param2);
      }
      
      public function get gameMode() : String
      {
         return _gameMode;
      }
      
      internal function gameSettings_confirm() : void
      {
         _uiGameSettings.display = false;
         _stageContainer.focus = _uiContainer;
         _uiCharacterSelect = new CharacterSelect(this);
      }
      
      internal function howToPlay() : void
      {
         _uiGameStart.display = false;
         _stageContainer.focus = _uiContainer;
         if(_uiHowToPlay == null)
         {
            _uiHowToPlay = new HowToPlay(this,1);
         }
         else
         {
            _uiHowToPlay.display = true;
         }
      }
      
      public function set levels(param1:int) : void
      {
         _levels = param1;
      }
      
      public function get playerNum() : int
      {
         return _playerNum;
      }
      
      internal function back(param1:AbstractUi) : void
      {
         if(param1 as GameSettings)
         {
            _uiGameSettings.display = false;
            _uiGameSettings = null;
            _uiGameStart.display = true;
         }
         else if(param1 as CharacterSelect)
         {
            _uiCharacterSelect.display = false;
            _uiCharacterSelect.clearListener();
            _uiCharacterSelect = null;
            _uiGameSettings.display = true;
         }
         else if(param1 as HowToPlay)
         {
            _uiHowToPlay.display = false;
            _uiGameStart.display = true;
         }
         else if(param1 as ScoreList)
         {
            _uiScoreList.display = false;
            _uiScoreList = null;
            if(_uiGameStart != null)
            {
               _uiGameStart.display = true;
            }
            else
            {
               _stageContainer.removeChild(_bgMc);
               _bgMc = null;
               setBg();
               firstUi();
            }
         }
         else if(param1 as Credits)
         {
            _uiCredits.previousUi.display = true;
            _uiCredits.display = false;
            _uiCredits = null;
         }
      }
      
      internal function gameStart_start() : void
      {
         _uiGameStart.display = false;
         _stageContainer.focus = _uiContainer;
         _uiGameSettings = new GameSettings(this);
      }
      
      public function reStartHandle() : void
      {
         _stageContainer.removeChild(_bgMc);
         _uiLoadingMap.display = false;
         _uiLoadingMap = null;
         _soundManger.creatGameMusic();
      }
      
      internal function get quality() : String
      {
         return _quality;
      }
      
      public function set enemiesNum(param1:int) : void
      {
         _enemiesNum = param1;
      }
      
      public function twoPKill(param1:int, param2:int) : void
      {
         _stageContainer.addChildAt(_bgMc,0);
         _uiGameInterFace.display = false;
         _uiGameInterFace = null;
         _uiTwoPKill = new TwoPKill(this,param1,param2);
         if(gameMode == "kill")
         {
            _uiTwoPKill.onePKill = _game.playerArr[0].killModePoint;
            _uiTwoPKill.onePTime = _game.playerArr[0].timePoint;
            _uiTwoPKill.onePDifficulty = _game.playerArr[0].diffiPoint;
            _uiTwoPKill.onePScore = _game.playerArr[0].levelPoint;
            _uiTwoPKill.onePTotal = _game.playerArr[0].totalPoint;
            _uiTwoPKill.twoPKill = _game.playerArr[1].killModePoint;
            _uiTwoPKill.twoPTime = _game.playerArr[1].timePoint;
            _uiTwoPKill.twoPDifficulty = _game.playerArr[1].diffiPoint;
            _uiTwoPKill.twoPScore = _game.playerArr[1].levelPoint;
            _uiTwoPKill.twoPTotal = _game.playerArr[1].totalPoint;
         }
         else if(gameMode == "collect")
         {
            _uiTwoPKill.onePKill = _game.playerArr[0].coinModePoint;
            _uiTwoPKill.onePTime = _game.playerArr[0].timePoint;
            _uiTwoPKill.onePDifficulty = _game.playerArr[0].diffiPoint;
            _uiTwoPKill.onePScore = _game.playerArr[0].levelPoint;
            _uiTwoPKill.onePTotal = _game.playerArr[0].totalPoint;
            _uiTwoPKill.twoPKill = _game.playerArr[1].coinModePoint;
            _uiTwoPKill.twoPTime = _game.playerArr[1].timePoint;
            _uiTwoPKill.twoPDifficulty = _game.playerArr[1].diffiPoint;
            _uiTwoPKill.twoPScore = _game.playerArr[1].levelPoint;
            _uiTwoPKill.twoPTotal = _game.playerArr[1].totalPoint;
         }
         else if(gameMode == "color")
         {
            _uiTwoPKill.onePKill = _game.playerArr[0].colorModePoint;
            _uiTwoPKill.onePTime = _game.playerArr[0].timePoint;
            _uiTwoPKill.onePDifficulty = _game.playerArr[0].diffiPoint;
            _uiTwoPKill.onePScore = _game.playerArr[0].levelPoint;
            _uiTwoPKill.onePTotal = _game.playerArr[0].totalPoint;
            _uiTwoPKill.twoPKill = _game.playerArr[1].colorModePoint;
            _uiTwoPKill.twoPTime = _game.playerArr[1].timePoint;
            _uiTwoPKill.twoPDifficulty = _game.playerArr[1].diffiPoint;
            _uiTwoPKill.twoPScore = _game.playerArr[1].levelPoint;
            _uiTwoPKill.twoPTotal = _game.playerArr[1].totalPoint;
         }
      }
      
      internal function get linksNum() : int
      {
         return _linksNum;
      }
      
      private function init() : void
      {
         setBg();
         _uiContainer = new Sprite();
         _stageContainer.addChild(_uiContainer);
         _linksNum = language.branding_nr;
         _buttonLanguageNum = language.language_nr;
         _soundManger = new SoundManger();
         _soundManger.creatUiMusic();
         _uiGameStart = new GameStart(this,_soundManger);
         addEventListener(Event.ENTER_FRAME,enterFrameHandle);
      }
      
      public function set currentLevel(param1:int) : void
      {
         _uiGameInterFace.currentLevel = param1;
      }
      
      public function get stageContainer() : Stage
      {
         return _stageContainer;
      }
      
      public function gamePause() : void
      {
         if(_game.control.pauseGame == true)
         {
            _game.gameUnPause();
            _pauseHelp.display = false;
            _pauseHelp = null;
         }
         else
         {
            _game.gamePause();
            pauseHelp();
         }
      }
      
      public function onePKill(param1:int, param2:int) : void
      {
         _stageContainer.addChildAt(_bgMc,0);
         _uiGameInterFace.display = false;
         _uiGameInterFace = null;
         _uiOnePKill = new OnePKill(this,param1,param2);
         if(gameMode == "kill")
         {
            _uiOnePKill.onePKill = _game.playerArr[0].killModePoint;
            _uiOnePKill.onePTime = _game.playerArr[0].timePoint;
            _uiOnePKill.onePDifficulty = _game.playerArr[0].diffiPoint;
            _uiOnePKill.onePScore = _game.playerArr[0].levelPoint;
            _uiOnePKill.totalScore = _game.playerArr[0].totalPoint;
         }
         else if(gameMode == "collect")
         {
            _uiOnePKill.onePKill = _game.playerArr[0].coinModePoint;
            _uiOnePKill.onePTime = _game.playerArr[0].timePoint;
            _uiOnePKill.onePDifficulty = _game.playerArr[0].diffiPoint;
            _uiOnePKill.onePScore = _game.playerArr[0].levelPoint;
            _uiOnePKill.totalScore = _game.playerArr[0].totalPoint;
         }
         else if(gameMode == "color")
         {
            _uiOnePKill.onePKill = _game.playerArr[0].colorModePoint;
            _uiOnePKill.onePTime = _game.playerArr[0].timePoint;
            _uiOnePKill.onePDifficulty = _game.playerArr[0].diffiPoint;
            _uiOnePKill.onePScore = _game.playerArr[0].levelPoint;
            _uiOnePKill.totalScore = _game.playerArr[0].totalPoint;
         }
      }
      
      public function get stages() : String
      {
         return _stages;
      }
      
      public function get twoPRobot() : int
      {
         return _twoPRobot;
      }
      
      internal function firstUi() : void
      {
         _uiGameStart = new GameStart(this,_soundManger);
         _soundManger.creatUiMusic();
      }
      
      public function set gameMode(param1:String) : void
      {
         _gameMode = param1;
      }
      
      public function twoPScore(param1:int) : void
      {
         _stageContainer.addChildAt(_bgMc,0);
         _uiGameInterFace.display = false;
         _uiGameInterFace = null;
         _uiTwoPScore = new TwoPScore(this,param1);
         _uiTwoPScore.onePBox = _game.playerArr[0].boxPoint;
         _uiTwoPScore.onePItem = _game.playerArr[0].itemPoint;
         _uiTwoPScore.onePKill = _game.playerArr[0].killPoint;
         _uiTwoPScore.onePTime = _game.playerArr[0].timePoint;
         _uiTwoPScore.onePDiffi = _game.playerArr[0].diffiPoint;
         _uiTwoPScore.onePLevel = _game.playerArr[0].levelPoint;
         _uiTwoPScore.onePTotal = _game.playerArr[0].totalPoint;
         _uiTwoPScore.twoPBox = _game.playerArr[1].boxPoint;
         _uiTwoPScore.twoPItem = _game.playerArr[1].itemPoint;
         _uiTwoPScore.twoPKill = _game.playerArr[1].killPoint;
         _uiTwoPScore.twoPTime = _game.playerArr[1].timePoint;
         _uiTwoPScore.twoPDiffi = _game.playerArr[1].diffiPoint;
         _uiTwoPScore.twoPLevel = _game.playerArr[1].levelPoint;
         _uiTwoPScore.twoPTotal = _game.playerArr[1].totalPoint;
      }
      
      public function get levels() : int
      {
         return _levels;
      }
      
      public function set difficulty(param1:String) : void
      {
         _difficulty = param1;
      }
      
      public function twoPGameOver(param1:int, param2:int, param3:int) : void
      {
         _stageContainer.addChildAt(_bgMc,0);
         _uiGameInterFace.display = false;
         _uiGameInterFace = null;
         _uiTwoGameOver = new TwoPGameOver(this,param1,param2,param3);
      }
      
      public function get enemiesNum() : int
      {
         if(_playerNum >= 3)
         {
            return Math.min(_enemiesNum,4 - _playerNum);
         }
         return _enemiesNum;
      }
      
      internal function gameStart() : void
      {
         var _loc1_:BitmapData = null;
         var _loc2_:Bitmap = null;
         var _loc3_:int = 0;
         _stageArr = new Array("Snow","Disce","Factory","Beach","Mine","Center");
         if(_stages == "random")
         {
            _playerChosStage = "random";
            if(_stageArr.indexOf(_gameLostStages) != -1)
            {
               _stageArr.splice(_stageArr.indexOf(_gameLostStages),1);
               _loc3_ = Math.floor(Math.random() * _stageArr.length);
               _stages = _stageArr[_loc3_];
               _stageArr.splice(_loc3_,1);
               _stageArr.push(_gameLostStages);
               _gameLostStages = null;
            }
            else
            {
               _loc3_ = Math.floor(Math.random() * _stageArr.length);
               _stages = _stageArr[_loc3_];
               _stageArr.splice(_loc3_,1);
            }
         }
         _uiCharacterSelect.display = false;
         _stageContainer.focus = _uiContainer;
         _uiGameStart = null;
         _uiGameSettings = null;
         _uiCharacterSelect = null;
         if(_uiHowToPlay == null)
         {
            _uiHowToPlay = new HowToPlay(this,1);
            _uiHowToPlay.display = false;
         }
         _uiScoreList = new ScoreList(this);
         _uiScoreList.display = false;
         _uiScoreList = null;
         _soundManger.nullUiMusic();
         _loc1_ = new BitmapData(610 * hdScale,460 * hdScale,true,1);
         _loc1_.draw(_bgMc,new Matrix(hdScale,0,0,hdScale),null,null,null,true);
         _loc2_ = new Bitmap(_loc1_,"auto",true);
         _loc2_.scaleX = 1 / hdScale;
         _loc2_.scaleY = 1 / hdScale;
         _stageContainer.removeChild(_bgMc);
         _bgMc = new MovieClip();
         _bgMc.addChild(_loc2_);
         _stageContainer.addChildAt(_bgMc,0);
         loadingMap();
         _game = new Game(this);
      }
      
      private function isExtraHuman(param1:int) : Boolean
      {
         var _rest:Array = null;
         var _k:int = 0;
         if(_playerNum < 3)
         {
            return false;
         }
         _rest = new Array();
         _k = 0;
         while(_k < 4)
         {
            if(_k != _onePRobot && _k != _twoPRobot)
            {
               _rest.push(_k);
            }
            _k++;
         }
         _k = 0;
         while(_k < _playerNum - 2 && _k < _rest.length)
         {
            if(_rest[_k] == param1)
            {
               return true;
            }
            _k++;
         }
         return false;
      }
      
      public function gameInterFace() : GameInterFace
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         trace("<------------------------------------_onePRobot: " + _onePRobot + "   " + "_twoPRobot: " + _twoPRobot + "-------------------------------------->");
         _uiGameInterFace = new GameInterFace(this);
         _loc1_ = 0;
         _loc2_ = 0;
         while(_loc2_ < _uiGameInterFace.uiArr.length)
         {
            if(_loc2_ == _onePRobot)
            {
               _uiGameInterFace.uiArr[_loc2_].gotoAndStop(2);
            }
            else if(_loc2_ == _twoPRobot)
            {
               _uiGameInterFace.uiArr[_loc2_].gotoAndStop(3);
            }
            else if(isExtraHuman(_loc2_))
            {
               _uiGameInterFace.uiArr[_loc2_].gotoAndStop(1);
            }
            else if(_loc1_ < _enemiesNum)
            {
               _loc1_++;
            }
            else
            {
               _uiGameInterFace.uiArr[_loc2_].gotoAndStop(4);
            }
            _loc2_++;
         }
         return _uiGameInterFace;
      }
      
      public function get soundManager() : SoundManger
      {
         return _soundManger;
      }
      
      internal function gameReStart(param1:Boolean) : void
      {
         var _loc2_:int = 0;
         if(!param1)
         {
            if(_playerChosStage == "random")
            {
               _loc2_ = Math.floor(Math.random() * _stageArr.length);
               _stages = _stageArr[_loc2_];
               _stageArr.splice(_loc2_,1);
               if(_stageArr.length == 0)
               {
                  _stageArr = new Array("Snow","Disce","Factory","Beach","Mine","Center");
               }
            }
         }
         if(gameMode == "arcade")
         {
            if(_playerNum > 1)
            {
               _uiTwoPScore.display = false;
               _uiTwoPScore = null;
            }
            else
            {
               _uiOnePScore.display = false;
               _uiOnePScore = null;
            }
         }
         else if(_playerNum > 1)
         {
            _uiTwoPKill.display = false;
            _uiTwoPKill = null;
         }
         else
         {
            _uiOnePKill.display = false;
            _uiOnePKill = null;
         }
         _stageContainer.focus = _uiContainer;
         _soundManger.levelMusicNum = _game.currentLevels;
         loadingMap();
         _game.gameReInit();
      }
      
      public function get difficulty() : String
      {
         return _difficulty;
      }
      
      public function set playerNum(param1:int) : void
      {
         var _fv:int = 0;
         _playerNum = param1;
         if(param1 > 1)
         {
            _fv = int(_stageContainer.loaderInfo.parameters.players);
            if(_fv >= 3 && _fv <= 4)
            {
               _playerNum = _fv;
            }
         }
      }
      
      public function get threePRobot() : int
      {
         return _threePRobot;
      }
      
      public function set threePRobot(param1:int) : void
      {
         _threePRobot = param1;
      }
      
      public function get fourPRobot() : int
      {
         return _fourPRobot;
      }
      
      public function set fourPRobot(param1:int) : void
      {
         _fourPRobot = param1;
      }
      
      public function set onePRobot(param1:int) : void
      {
         _onePRobot = param1;
      }
      
      internal function creatCredits(param1:AbstractUi) : void
      {
         param1.display = false;
         _uiCredits = new Credits(this,param1);
      }
      
      public function get onePRobot() : int
      {
         return _onePRobot;
      }
      
      internal function gameOver(param1:int, ... rest) : void
      {
         _game = null;
         _uiGameInterFace = null;
         _stageContainer.addChildAt(_bgMc,0);
         if(gameMode == "arcade")
         {
            if(_playerNum == 1)
            {
               _uiOnePScore.display = false;
               _uiOneGameOver = new OnePGameOver(this,_uiOnePScore.total,param1);
               _uiOnePScore = null;
            }
            else
            {
               _uiTwoPScore.display = false;
               _uiTwoGameOver = new TwoPGameOver(this,_uiTwoPScore.onePTotal,_uiTwoPScore.twoPTotal,param1);
               _uiTwoPScore = null;
            }
         }
         else if(_playerNum == 1)
         {
            _uiOnePKill.display = false;
            _uiOneGameOver = new OnePGameOver(this,_uiOnePKill.totalScore,param1);
            _uiOnePKill = null;
         }
         else
         {
            _uiTwoPKill.display = false;
            _uiTwoGameOver = new TwoPGameOver(this,_uiTwoPKill.onePTotal,_uiTwoPKill.twoPTotal,param1);
            _uiTwoPKill = null;
         }
      }
      
      internal function get game() : Game
      {
         return _game;
      }
      
      private function enterFrameHandle(param1:Event) : void
      {
         FRateLimiter.limitFrame(40);
      }
      
      internal function set quality(param1:String) : void
      {
         _quality = param1;
      }
   }
}

