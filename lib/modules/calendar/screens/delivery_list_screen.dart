import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import 'delivery_details_screen.dart';

class DeliveryListScreen extends StatefulWidget {
 const DeliveryListScreen({super.key});
 @override State<DeliveryListScreen> createState()=>_DeliveryListScreenState();
}
class _DeliveryListScreenState extends State<DeliveryListScreen>{
 String filter='Upcoming';
 DateTime day(DateTime d)=>DateTime(d.year,d.month,d.day);
 List<TailorOrder> get orders{final now=day(DateTime.now());return OrderStore.instance.orders.where((o){if(o.status=='Cancelled')return false;final d=day(o.deliveryDate);if(filter=='History')return o.status=='Delivered';if(filter=='Overdue')return o.status!='Delivered'&&d.isBefore(now);return o.status!='Delivered'&&!d.isBefore(now);}).toList()..sort((a,b)=>a.deliveryDate.compareTo(b.deliveryDate));}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Delivery schedule',style:TextStyle(fontWeight:FontWeight.w900))),body:Column(children:[
  Padding(padding:const EdgeInsets.all(12),child:Row(children:['Upcoming','Overdue','History'].map((s)=>Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:ChoiceChip(label:Center(child:Text(s,style:const TextStyle(fontSize:10))),selected:filter==s,onSelected:(_)=>setState(()=>filter=s),selectedColor:AppColors.sand)))).toList())),
  Expanded(child:orders.isEmpty?Center(child:Text('No '+filter.toLowerCase()+' deliveries',style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.muted))):ListView.separated(padding:const EdgeInsets.all(16),itemCount:orders.length,separatorBuilder:(_,__)=>const SizedBox(height:8),itemBuilder:(context,i){final o=orders[i],late=day(o.deliveryDate).isBefore(day(DateTime.now()))&&o.status!='Delivered';return Card(color:AppColors.surface,child:ListTile(onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>DeliveryDetailsScreen(orderId:o.id)));if(mounted)setState((){});},title:Text(OrderStore.instance.customerName(o.customerId),style:const TextStyle(fontWeight:FontWeight.w900,fontSize:13)),subtitle:Text(o.id+' • '+o.items.map((e)=>e.garment).join(', ')+'\\n'+date(o.deliveryDate),style:const TextStyle(fontSize:10)),isThreeLine:true,trailing:Text(late?'OVERDUE':o.status,style:TextStyle(fontSize:9,color:late?AppColors.danger:AppColors.olive,fontWeight:FontWeight.w900))));})),
 ]));
 String date(DateTime d)=>d.day.toString().padLeft(2,'0')+'/'+d.month.toString().padLeft(2,'0')+'/'+d.year.toString();
}
