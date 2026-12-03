import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import '../models/payment_transaction.dart';
import '../services/payment_store.dart';
import 'payment_receipt_screen.dart';

class PaymentFormScreen extends StatefulWidget {
  const PaymentFormScreen({super.key, required this.order, this.refund = false});
  final TailorOrder order;
  final bool refund;
  @override State<PaymentFormScreen> createState()=>_PaymentFormScreenState();
}
class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _amount=TextEditingController(); final _note=TextEditingController();
  String _method='Cash'; DateTime _date=DateTime.now();
  final _methods=['Cash','UPI','Card','Bank transfer','Other'];
  bool _saving=false;
  @override void dispose(){_amount.dispose();_note.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final balance=PaymentStore.instance.balanceFor(widget.order);
    final max=widget.refund ? widget.order.total-balance : balance;
    return Scaffold(appBar:AppBar(title:Text(widget.refund?'Record refund':'Collect payment')),body:GestureDetector(behavior:HitTestBehavior.translucent,onTap:()=>FocusScope.of(context).unfocus(),child:ListView(padding:const EdgeInsets.all(20),children:[
      Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.order.id,style:const TextStyle(color:AppColors.muted,fontSize:11)),const SizedBox(height:8),Text('Order balance  ₹${balance.toStringAsFixed(2)}',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:18)),Text('Maximum ${widget.refund?'refundable':'collectable'}: ₹${max.toStringAsFixed(2)}',style:const TextStyle(color:AppColors.muted,fontSize:11))])),
      const SizedBox(height:20),TextField(controller:_amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:widget.refund?'Refund amount':'Payment amount',prefixText:'₹ ',hintText:'0.00')),
      const SizedBox(height:14),DropdownButtonFormField<String>(value:_method,decoration:const InputDecoration(labelText:'Payment method'),items:_methods.map((m)=>DropdownMenuItem(value:m,child:Text(m))).toList(),onChanged:(v)=>setState(()=>_method=v??'Cash')),
      const SizedBox(height:14),ListTile(contentPadding:EdgeInsets.zero,title:const Text('Transaction date'),subtitle:Text('${_date.day}/${_date.month}/${_date.year}'),trailing:const FaIcon(FontAwesomeIcons.calendarDays,size:16),onTap:()async{final d=await showDatePicker(context:context,initialDate:_date,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)setState(()=>_date=d);}),
      TextField(controller:_note,maxLines:2,decoration:const InputDecoration(labelText:'Note (optional)')),
      const SizedBox(height:24),SizedBox(height:52,child:ElevatedButton(onPressed:_saving?null:()=>_save(max),child:Text(widget.refund?'Save refund':'Record payment'))),
    ])));
  }
  void _save(double max){
    final amount=double.tryParse(_amount.text.trim());
    if(amount==null||amount<=0||amount>max){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Enter an amount between 0.01 and ₹${max.toStringAsFixed(2)}')));return;}
    setState(()=>_saving=true);
    final entry=PaymentStore.instance.add(orderId:widget.order.id,amount:amount,method:_method,date:_date,type:widget.refund?PaymentType.refund:PaymentType.collection,note:_note.text.trim());
    if(entry==null){setState(()=>_saving=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Unable to record this transaction.')));return;}
    Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>PaymentReceiptScreen(transaction:entry)));
  }
}
