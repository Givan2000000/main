package actionSprite
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.geom.Matrix;
   import actionSprite.ui.UiManager;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   
   public class Box extends AbstractItem
   {
      
      private static var _hdCache:Object = {};
      
      private var _itemNum:int;
      
      private var _mapMaster:MapMaster;
      
      public function Box(param1:Game, param2:int, param3:int, param4:int)
      {
         _game = param1;
         _mapMaster = _game.mapMaster;
         super();
         init(param2,param3,param4);
      }
      
      private function init(param1:int, param2:int, param3:int) : void
      {
         _itemNum = param1;
         _map.addItem(this,param2,param3);
         _mainContainer = _game.getDisArr(yGrid).getChildAt(1) as Sprite;
         _mainContainer.addChild(_container);
         setItem(param1);
      }
      
      private function brickExp() : void
      {
         var _loc1_:Class = null;
         var _loc2_:MovieClip = null;
         _loc1_ = getDefinitionByName("brickExp") as Class;
         _loc2_ = MovieClip(new _loc1_());
         _container.removeChild(_mc);
         _mc = _loc2_;
         _container.addChild(_mc);
         _game.control.addBrickExp(countBrickExp);
      }
      
      internal function deleteBox() : void
      {
         brickExp();
      }
      
      private function countBrickExp() : void
      {
         if(_mc.currentFrame == _mc.totalFrames)
         {
            _mc = null;
            _mainContainer.removeChild(_container);
            creatProp();
            _game.control.minBrickExp(countBrickExp);
         }
      }
      
      private function creatProp() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Class = null;
         var _loc3_:Class = null;
         if(_mapMaster.propCurrent < _mapMaster.propTotal)
         {
            if(Math.random() < _mapMaster.propProb)
            {
               _loc1_ = Math.floor(Math.random() * _mapMaster.propArr.length);
               _loc2_ = _mapMaster.propArr[_loc1_];
               if(_loc2_ == PlaneProp || _loc2_ == BulldozerProp || _loc2_ == CarProp || _loc2_ == FrogProp)
               {
                  if(_mapMaster.vehicleNum > 0)
                  {
                     new _loc2_(_game,xGrid,yGrid);
                     _mapMaster.propCurrent = 1;
                     --_mapMaster.vehicleNum;
                  }
                  else
                  {
                     trace("交通工具超出上限...");
                     for each(_loc3_ in _mapMaster.propArr)
                     {
                        if(_loc3_ == PlaneProp || _loc3_ == BulldozerProp || _loc3_ == CarProp || _loc3_ == FrogProp)
                        {
                           _mapMaster.propArr.splice(_mapMaster.propArr.indexOf(_loc3_),1);
                        }
                     }
                  }
               }
               else
               {
                  new _loc2_(_game,xGrid,yGrid);
                  _mapMaster.propCurrent = 1;
               }
            }
         }
      }
      
      private function setItem(param1:int) : void
      {
         var _loc2_:Class = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Sprite = null;
         var _loc5_:BitmapData = null;
         var _loc6_:Bitmap = null;
         _mc = new MovieClip();
         _loc2_ = getDefinitionByName("brick") as Class;
         _loc3_ = MovieClip(new _loc2_());
         _loc4_ = new Sprite();
         _loc4_.addChild(_loc3_);
         _loc3_.x = 50;
         _loc3_.y = 50;
         _loc3_.gotoAndStop(param1);
         if(_hdCache[param1] == null)
         {
            _loc5_ = new BitmapData(150 * UiManager.hdScale,150 * UiManager.hdScale,true,1);
            _loc5_.draw(_loc4_,new Matrix(UiManager.hdScale,0,0,UiManager.hdScale),null,null,null,true);
            _hdCache[param1] = _loc5_;
         }
         _loc5_ = _hdCache[param1];
         _loc6_ = new Bitmap(_loc5_,"auto",true);
         _loc6_.scaleX = 1 / UiManager.hdScale;
         _loc6_.scaleY = 1 / UiManager.hdScale;
         _loc6_.x = -50;
         _loc6_.y = -50;
         _mc.addChild(_loc6_);
         _container.addChild(_mc);
      }
      
      internal function setVisible(param1:Boolean) : void
      {
         if(param1 == true)
         {
            _container.addChild(_mc);
         }
         else
         {
            _container.removeChild(_mc);
         }
      }
      
      public function set yGrid(param1:int) : void
      {
         _yGrid = param1;
      }
      
      public function set xGrid(param1:int) : void
      {
         _xGrid = param1;
      }
   }
}

