import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import 'delivery_list_screen.dart';
import 'delivery_details_screen.dart';

class CalendarScreen extends StatefulWidget {
 const CalendarScreen({super.key});
 @override State<CalendarScreen> createState()=>_CalendarScreenState();
}
class _CalendarScreenState extends State<CalendarScreen>{
 DateTime month=DateTime.now(), selected=DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day);
 String mode='Month';
 DateTime day(DateTime d)=>DateTime(d.year,d.month,d.day);
 List<TailorOrder> get dayOrders=>OrderStore.instance.orders.where((o)=>o.status!='Cancelled'&&day(o.deliveryDate)==selected).toList();
 @override Widget build(BuildContext context){
  final today=day(DateTime.now()), all=OrderStore.instance.orders.where((o)=>o.status!='Cancelled').toList();
  final upcoming=all.where((o)=>o.status!='Delivered'&&!day(o.deliveryDate).isBefore(today)).length;
  final overdue=all.where((o)=>o.status!='Delivered'&&day(o.deliveryDate).isBefore(today)).length;
  return Scaffold(appBar:AppBar(title:const Text('Calendar',style:TextStyle(fontWeight:FontWeight.w900)),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const DeliveryListScreen())),icon:const FaIcon(FontAwesomeIcons.listCheck,size:17,color:AppColors.brown))]),
   body:ListView(padding:const EdgeInsets.all(18),children:[
    Row(children:[metric('Upcoming',upcoming,AppColors.olive),const SizedBox(width:8),metric('Overdue',overdue,AppColors.danger),const SizedBox(width:8),metric('Orders',all.length,AppColors.brown)]),
    const SizedBox(height:18),
    Row(children:[Expanded(child:Text(monthName(month.month)+' '+month.year.toString(),style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>setState(()=>month=DateTime(month.year,month.month-1)),icon:const FaIcon(FontAwesomeIcons.chevronLeft,size:13)),IconButton(onPressed:()=>setState(()=>month=DateTime(month.year,month.month+1)),icon:const FaIcon(FontAwesomeIcons.chevronRight,size:13))]),
    SegmentedButton<String>(segments:const[ButtonSegment(value:'Month',label:Text('Month')),ButtonSegment(value:'Week',label:Text('Week')),ButtonSegment(value:'Day',label:Text('Day'))],selected:{mode},onSelectionChanged:(v)=>setState(()=>mode=v.first)),
    const SizedBox(height:12),if(mode=='Month') monthGrid() else period(),
    const SizedBox(height:18),
    Text('Schedule • '+selected.day.toString()+' '+monthName(selected.month),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900)),
    const SizedBox(height:9),
    if(dayOrders.isEmpty) const Padding(padding:EdgeInsets.all(25),child:Text('No orders scheduled for this day.',textAlign:TextAlign.center,style:TextStyle(color:AppColors.muted,fontSize:12)))
    else ...dayOrders.map((o)=>Card(color:AppColors.surface,child:ListTile(onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>DeliveryDetailsScreen(orderId:o.id)));if(mounted)setState((){});},leading:const FaIcon(FontAwesomeIcons.scissors,color:AppColors.brown,size:16),title:Text(OrderStore.instance.customerName(o.customerId),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),subtitle:Text(o.id+' • '+o.items.map((e)=>e.garment).join(', '),style:const TextStyle(fontSize:10)),trailing:const FaIcon(FontAwesomeIcons.chevronRight,size:11))))
   ]));
 }
 Widget monthGrid(){
  final offset=DateTime(month.year,month.month,1).weekday%7, count=DateTime(month.year,month.month+1,0).day, rows=((offset+DateTime(month.year,month.month+1,0).day)/7).ceil();
  return Column(children:[
   Row(children:['S','M','T','W','T','F','S'].map((s)=>Expanded(child:Center(child:Text(s,style:const TextStyle(fontSize:10,color:AppColors.muted)) ))).toList()),
   ...List.generate(rows,(r)=>Row(children:List.generate(7,(c){
    final n=r*7+c-offset+1;if(n<1||n>count)return const Expanded(child:SizedBox(height:43));
    final d=DateTime(month.year,month.month,n), chosen=day(d)==selected, has=OrderStore.instance.orders.any((o)=>o.status!='Cancelled'&&day(o.deliveryDate)==d);
    return Expanded(child:GestureDetector(onTap:()=>setState(()=>selected=d),child:AnimatedContainer(duration:const Duration(milliseconds:160),height:43,margin:const EdgeInsets.all(2),decoration:BoxDecoration(color:chosen?AppColors.brown:Colors.transparent,borderRadius:BorderRadius.circular(10)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(n.toString(),style:TextStyle(color:chosen?Colors.white:AppColors.ink,fontWeight:FontWeight.w800)),const SizedBox(height:3),Container(width:5,height:5,decoration:BoxDecoration(shape:BoxShape.circle,color:has?(chosen?Colors.white:AppColors.olive):Colors.transparent))]))));
   })))
  ]);
 }
 Widget period(){
  final start=mode=='Week'?selected.subtract(Duration(days:selected.weekday%7)):selected, len=mode=='Week'?7:1;
  return Row(children:List.generate(len,(i){final d=start.add(Duration(days:i)),chosen=day(d)==selected, count=OrderStore.instance.orders.where((o)=>o.status!='Cancelled'&&day(o.deliveryDate)==day(d)).length;
   return Expanded(child:GestureDetector(onTap:()=>setState(()=>selected=day(d)),child:Container(margin:const EdgeInsets.all(2),padding:const EdgeInsets.symmetric(vertical:12),decoration:BoxDecoration(color:chosen?AppColors.brown:AppColors.surface,borderRadius:BorderRadius.circular(12)),child:Column(children:[Text(['S','M','T','W','T','F','S'][d.weekday%7],style:TextStyle(color:chosen?Colors.white:AppColors.muted,fontSize:9)),Text(d.day.toString(),style:TextStyle(color:chosen?Colors.white:AppColors.ink,fontWeight:FontWeight.w900)),Text(count.toString(),style:TextStyle(color:chosen?Colors.white:AppColors.olive,fontSize:9))]))));
  }));
 }
 Widget metric(String label,int value,Color color)=>Expanded(child:Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(13),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value.toString(),style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:color)),Text(label,style:const TextStyle(fontSize:9,color:AppColors.muted))])));
 String monthName(int m)=>const['January','February','March','April','May','June','July','August','September','October','November','December'][m-1];
}
