import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/services/customer_store.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import '../../orders/screens/order_details_screen.dart';

class DeliveryDetailsScreen extends StatefulWidget {
 const DeliveryDetailsScreen({super.key,required this.orderId});
 final String orderId;
 @override State<DeliveryDetailsScreen> createState()=>_DeliveryDetailsScreenState();
}
class _DeliveryDetailsScreenState extends State<DeliveryDetailsScreen>{
 TailorOrder? get order=>OrderStore.instance.find(widget.orderId);
 Future<void> reschedule(TailorOrder o)async{
  final initial=o.deliveryDate.isBefore(DateTime.now())?DateTime.now():o.deliveryDate;
  final picked=await showDatePicker(context:context,initialDate:initial,firstDate:DateTime(2020),lastDate:DateTime(2100),helpText:'Choose delivery date');
  if(picked==null||!mounted)return;OrderStore.instance.reschedule(o,picked);setState((){});ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Delivery date updated.')));
 }
 @override Widget build(BuildContext context){
  final o=order;if(o==null)return const Scaffold(body:Center(child:Text('Order not found')));
  final c=CustomerStore.instance.find(o.customerId), paid=o.balance<=0, today=DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day), due=DateTime(o.deliveryDate.year,o.deliveryDate.month,o.deliveryDate.day), late=o.status!='Delivered'&&o.status!='Cancelled'&&due.isBefore(today);
  return Scaffold(appBar:AppBar(title:const Text('Delivery details',style:TextStyle(fontWeight:FontWeight.w900))),body:ListView(padding:const EdgeInsets.all(20),children:[
   Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[AppColors.deepBrown,AppColors.brown]),borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(o.id,style:const TextStyle(color:Colors.white70,fontSize:10)),const SizedBox(height:8),Text(date(o.deliveryDate),style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),Text(late?'Delivery overdue':o.status,style:const TextStyle(color:Colors.white70,fontSize:11))])),
   const SizedBox(height:18),tile(FontAwesomeIcons.user,'Customer', (c?.name??'Unknown')+' • '+(c?.phone??'')),
   tile(FontAwesomeIcons.scissors,'Order',o.items.map((e)=>e.garment+' × '+e.quantity.toString()).join(', ')+' • '+o.status),
   tile(FontAwesomeIcons.wallet,'Payment', (paid?'Fully paid':'Payment pending')+' • Total ₹'+o.total.toStringAsFixed(0)+' • Balance ₹'+o.balance.toStringAsFixed(0)),
   const SizedBox(height:16),const Text('Delivery date history',style:TextStyle(fontWeight:FontWeight.w900,fontSize:15)),
   if(o.deliveryHistory.isEmpty)const Padding(padding:EdgeInsets.symmetric(vertical:10),child:Text('No date changes recorded.',style:TextStyle(color:AppColors.muted,fontSize:11)))
   else ...o.deliveryHistory.map((e)=>ListTile(dense:true,leading:const FaIcon(FontAwesomeIcons.clockRotateLeft,size:13,color:AppColors.brown),title:Text(date(e.newDate),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),subtitle:Text('Previously '+date(e.previousDate)+' • '+date(e.changedAt),style:const TextStyle(fontSize:10)))),
   const SizedBox(height:18),if(o.status!='Delivered'&&o.status!='Cancelled')ElevatedButton.icon(onPressed:()=>reschedule(o),icon:const FaIcon(FontAwesomeIcons.calendarDays,size:14),label:const Text('Reschedule delivery')),
   OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>OrderDetailsScreen(orderId:o.id))),icon:const FaIcon(FontAwesomeIcons.fileLines,size:14),label:const Text('Open full order details')),
  ]));
 }
 Widget tile(FaIconData icon,String title,String subtitle)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(14),border:Border.all(color:AppColors.border)),child:Row(children:[FaIcon(icon,size:15,color:AppColors.brown),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),Text(subtitle,style:const TextStyle(fontSize:10,color:AppColors.muted))]))]));
 String date(DateTime d)=>d.day.toString().padLeft(2,'0')+'/'+d.month.toString().padLeft(2,'0')+'/'+d.year.toString();
}
