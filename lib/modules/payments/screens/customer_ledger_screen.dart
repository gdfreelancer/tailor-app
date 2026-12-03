import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/services/customer_store.dart';
import '../../orders/services/order_store.dart';
import '../models/payment_transaction.dart';
import '../services/payment_store.dart';
import 'payment_receipt_screen.dart';

class CustomerLedgerScreen extends StatelessWidget {
 const CustomerLedgerScreen({super.key,required this.customerId}); final String customerId;
 @override Widget build(BuildContext context){final c=CustomerStore.instance.find(customerId);final orders=OrderStore.instance.forCustomer(customerId);final tx=PaymentStore.instance.forCustomer(customerId);final total=orders.fold<double>(0,(s,o)=>s+o.total);final received=tx.where((t)=>t.type==PaymentType.collection).fold<double>(0,(s,t)=>s+t.amount)-tx.where((t)=>t.type==PaymentType.refund).fold<double>(0,(s,t)=>s+t.amount);
 return Scaffold(appBar:AppBar(title:const Text('Customer ledger')),body:c==null?const Center(child:Text('Customer not found')):ListView(padding:const EdgeInsets.all(18),children:[
 Text(c.name,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),Text(c.phone,style:const TextStyle(color:AppColors.muted)),const SizedBox(height:16),
 Row(children:[_metric('Order value',total),const SizedBox(width:9),_metric('Net received',received),const SizedBox(width:9),_metric('Balance', (total-received).clamp(0,double.infinity).toDouble())]),
 const SizedBox(height:22),const Text('Orders',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:8),
 ...orders.map((o)=>ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:12),tileColor:AppColors.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),title:Text(o.id,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),subtitle:Text('${o.status} • Total ₹${o.total.toStringAsFixed(0)}',style:const TextStyle(fontSize:10)),trailing:Text('₹${PaymentStore.instance.balanceFor(o).toStringAsFixed(0)} due',style:const TextStyle(fontWeight:FontWeight.w800,color:AppColors.danger,fontSize:11)))),
 const SizedBox(height:18),const Text('Transactions',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:8),
 if(tx.isEmpty)const Text('No additional transactions recorded.',style:TextStyle(color:AppColors.muted,fontSize:12)),
 ...tx.map((t)=>ListTile(leading:FaIcon(t.type==PaymentType.refund?FontAwesomeIcons.arrowRotateLeft:FontAwesomeIcons.wallet,size:14,color:AppColors.brown),title:Text(t.type==PaymentType.refund?'Refund':'Payment',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12)),subtitle:Text('${t.orderId} • ${t.method}',style:const TextStyle(fontSize:10)),trailing:Text('₹${t.amount.toStringAsFixed(0)}'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>PaymentReceiptScreen(transaction:t))))),
 ]));}
 Widget _metric(String label,double value)=>Expanded(child:Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(14),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:9,color:AppColors.muted)),const SizedBox(height:5),Text('₹${value.toStringAsFixed(0)}',style:const TextStyle(fontSize:13,fontWeight:FontWeight.w900))])));
}
