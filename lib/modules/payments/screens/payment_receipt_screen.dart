import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/services/order_store.dart';
import '../models/payment_transaction.dart';
import '../services/payment_store.dart';

class PaymentReceiptScreen extends StatelessWidget {
  const PaymentReceiptScreen({super.key,required this.transaction});
  final PaymentTransaction transaction;
  @override Widget build(BuildContext context){
    final order=OrderStore.instance.find(transaction.orderId);
    return Scaffold(appBar:AppBar(title:const Text('Payment receipt')),body:ListView(padding:const EdgeInsets.all(22),children:[
      Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(22),border:Border.all(color:AppColors.border)),child:Column(children:[
        const FaIcon(FontAwesomeIcons.circleCheck,size:38,color:AppColors.olive),const SizedBox(height:12),Text(transaction.type==PaymentType.refund?'Refund recorded':'Payment received',style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text('₹${transaction.amount.toStringAsFixed(2)}',style:const TextStyle(fontSize:30,fontWeight:FontWeight.w900,color:AppColors.brown)),const SizedBox(height:22),_line('Receipt ID',transaction.id),_line('Order',transaction.orderId),_line('Customer',OrderStore.instance.customerName(transaction.customerId)),_line('Method',transaction.method),_line('Date','${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'),if(transaction.note.isNotEmpty)_line('Note',transaction.note),if(order!=null)_line('Balance remaining','₹${PaymentStore.instance.balanceFor(order).toStringAsFixed(2)}'),
      ])),const SizedBox(height:16),const Text('This receipt is a preview for the current app session.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:AppColors.muted))
    ]));
  }
  Widget _line(String a,String b)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Expanded(child:Text(a,style:const TextStyle(color:AppColors.muted,fontSize:12))),Flexible(child:Text(b,textAlign:TextAlign.right,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)))]));
}
