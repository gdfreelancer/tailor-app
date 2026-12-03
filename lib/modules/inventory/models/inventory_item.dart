class StockMovement {
  StockMovement({required this.id,required this.quantity,required this.date,required this.reason,this.note=''}) : isAddition=quantity>0;
  final String id; final int quantity; final DateTime date; final String reason; final String note; final bool isAddition;
}
class InventoryItem {
  InventoryItem({required this.id,required this.name,required this.category,required this.quantity,required this.unit,required this.reorderLevel,required this.unitCost,this.supplier='',this.notes='',DateTime? updatedAt})
    : updatedAt=updatedAt??DateTime.now();
  final String id; String name; String category; int quantity; String unit; int reorderLevel; double unitCost; String supplier; String notes; DateTime updatedAt;
  final List<StockMovement> movements=[];
  bool get isLowStock=>quantity<=reorderLevel;
  double get stockValue=>quantity*unitCost;
}
