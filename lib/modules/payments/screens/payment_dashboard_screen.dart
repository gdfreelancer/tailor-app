import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/services/order_store.dart';
import '../services/payment_store.dart';
import 'payment_history_screen.dart';
import 'customer_ledger_screen.dart';

class PaymentDashboardScreen extends StatefulWidget { const PaymentDashboardScreen({super.key}); @override State<PaymentDashboardScreen> createState()=>_PaymentDashboardScreenState(); }
class _PaymentDashboardScreenState extends State<PaymentDashboardScreen>{
 @override Widget build(BuildContext context){final store=PaymentStore.instance;final orders=OrderStore.instance.orders.where((o)=>store.balanceFor(o)>0).toList();return Scaffold(appBar:AppBar(title:const Text('Payments')),body:ListView(padding:const EdgeInsets.all(18),children:[
 Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[AppColors.deepBrown,AppColors.brown]),borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('NET COLLECTION',style:TextStyle(color:Color(0xFFEAD9C8),fontSize:10,letterSpacing:1.2)),const SizedBox(height:8),Text('₹${(store.totalCollected-store.totalRefunded).toStringAsFixed(2)}',style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900)),const SizedBox(height:14),Row(children:[Expanded(child:_white('Collected','₹${store.totalCollected.toStringAsFixed(0)}')),Expanded(child:_white('Refunded','₹${store.totalRefunded.toStringAsFixed(0)}')),Expanded(child:_white('Outstanding','₹${store.outstanding.toStringAsFixed(0)}'))])])),
 const SizedBox(height:20),_action(context,'Transaction history','View collections and refunds',FontAwesomeIcons.clockRotateLeft,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PaymentHistoryScreen())).then((_){if(mounted)setState((){});})),
 const SizedBox(height:20),const Text('Outstanding orders',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),const SizedBox(height:9),
 if(orders.isEmpty)const Padding(padding:EdgeInsets.all(22),child:Text('All orders are settled. Great work!',textAlign:TextAlign.center,style:TextStyle(color:AppColors.muted))),
 ...orders.map((o)=>ListTile(tileColor:AppColors.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),title:Text(OrderStore.instance.customerName(o.customerId),style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800)),subtitle:Text(o.id,style:const TextStyle(fontSize:10,color:AppColors.muted)),trailing:Text('₹${store.balanceFor(o).toStringAsFixed(0)}',style:const TextStyle(color:AppColors.danger,fontWeight:FontWeight.w900)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CustomerLedgerScreen(customerId:o.customerId))).then((_){if(mounted)setState((){});}))),
 ]));}
 Widget _white(String l,String v)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(l,style:const TextStyle(color:Color(0xFFEAD9C8),fontSize:9)),const SizedBox(height:3),Text(v,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w800))]);
 Widget _action(BuildContext c,String t,String s,FaIconData i,VoidCallback f)=>ListTile(tileColor:AppColors.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15)),leading:FaIcon(i,color:AppColors.brown),title:Text(t,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w800)),subtitle:Text(s,style:const TextStyle(fontSize:10)),trailing:const FaIcon(FontAwesomeIcons.chevronRight,size:12),onTap:f);
}
