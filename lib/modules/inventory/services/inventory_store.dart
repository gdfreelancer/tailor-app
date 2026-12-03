import '../models/inventory_item.dart';
class InventoryStore {
 InventoryStore._(); static final InventoryStore instance=InventoryStore._();
 final List<InventoryItem> _items=[];
 List<InventoryItem> get items=>List.unmodifiable(_items);
 List<InventoryItem> get lowStock=>_items.where((e)=>e.isLowStock).toList();
 double get stockValue=>_items.fold(0,(s,e)=>s+e.stockValue);
 int get totalUnits=>_items.fold(0,(s,e)=>s+e.quantity);
 InventoryItem? find(String id){for(final e in _items){if(e.id==id)return e;}return null;}
 String _id()=>'STK-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';
 InventoryItem add({required String name,required String category,required int quantity,required String unit,required int reorderLevel,required double unitCost,String supplier='',String notes=''}){
  final e=InventoryItem(id:_id(),name:name,category:category,quantity:quantity,unit:unit,reorderLevel:reorderLevel,unitCost:unitCost,supplier:supplier,notes:notes);
  if(quantity>0)e.movements.add(StockMovement(id:'MOV-${DateTime.now().microsecondsSinceEpoch}',quantity:quantity,date:DateTime.now(),reason:'Opening stock'));
  _items.insert(0,e);return e;
 }
 void update(InventoryItem e,{required String name,required String category,required String unit,required int reorderLevel,required double unitCost,String supplier='',String notes=''}){e.name=name;e.category=category;e.unit=unit;e.reorderLevel=reorderLevel;e.unitCost=unitCost;e.supplier=supplier;e.notes=notes;e.updatedAt=DateTime.now();}
 bool adjust(InventoryItem e,{required int quantity,required String reason,String note=''}){if(quantity==0||e.quantity+quantity<0)return false;e.quantity+=quantity;e.updatedAt=DateTime.now();e.movements.insert(0,StockMovement(id:'MOV-${DateTime.now().microsecondsSinceEpoch}',quantity:quantity,date:DateTime.now(),reason:reason,note:note));return true;}
 void delete(InventoryItem e)=>_items.removeWhere((v)=>v.id==e.id);
}
