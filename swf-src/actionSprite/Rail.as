package actionSprite
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.geom.Matrix;
   import actionSprite.ui.UiManager;
   import flash.display.MovieClip;
   import flash.utils.getDefinitionByName;
   
   public class Rail extends AbstractLandform
   {
      
      private static var _hdCache:Object = {};
      
      private static var _railArr:Array = new Array();
      
      private var _railNum:int;
      
      public function Rail(param1:Game, param2:int, param3:int, param4:int)
      {
         _railNum = param4;
         super(param1,param2,param3);
      }
      
      internal static function addRailArr(param1:Rail) : void
      {
         _railArr.push(param1);
      }
      
      internal static function set railArr(param1:Array) : void
      {
         _railArr = param1;
      }
      
      internal static function get railArr() : Array
      {
         return _railArr;
      }
      
      override protected function init(param1:int, param2:int) : void
      {
         super.init(param1,param2);
         Rail.addRailArr(this);
      }
      
      override protected function addMap(param1:int, param2:int) : void
      {
         xPos = param1 * _game.gridWid;
         yPos = param2 * _game.gridWid;
      }
      
      override protected function setMc() : void
      {
         var _loc1_:Class = null;
         var _loc2_:MovieClip = null;
         var _loc3_:BitmapData = null;
         var _loc4_:Bitmap = null;
         _mc = new MovieClip();
         _loc1_ = getDefinitionByName("rail") as Class;
         _loc2_ = MovieClip(new _loc1_());
         _loc2_.gotoAndStop(_railNum);
         if(_hdCache[_railNum] == null)
         {
            _loc3_ = new BitmapData(40 * UiManager.hdScale,40 * UiManager.hdScale,true,1);
            _loc3_.draw(_loc2_,new Matrix(UiManager.hdScale,0,0,UiManager.hdScale),null,null,null,true);
            _hdCache[_railNum] = _loc3_;
         }
         _loc3_ = _hdCache[_railNum];
         _loc4_ = new Bitmap(_loc3_,"auto",true);
         _loc4_.scaleX = 1 / UiManager.hdScale;
         _loc4_.scaleY = 1 / UiManager.hdScale;
         _mc.addChild(_loc4_);
         _container.addChild(_mc);
      }
      
      internal function get railNum() : int
      {
         return _railNum;
      }
   }
}

