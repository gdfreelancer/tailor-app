import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/expense.dart';
import '../services/expense_store.dart';

class ExpenseFormScreen extends StatefulWidget { const ExpenseFormScreen({super.key,this.expense}); final Expense? expense; @override State<ExpenseFormScreen> createState()=>_ExpenseFormScreenState(); }
class _ExpenseFormScreenState extends State<ExpenseFormScreen>{
 final _title=TextEditingController();final _amount=TextEditingController();final _notes=TextEditingController();String _category='Other';String _method='Cash';DateTime _date=DateTime.now();
 @override void initState(){super.initState();final e=widget.expense;if(e!=null){_title.text=e.title;_amount.text=e.amount.toString();_notes.text=e.notes;_category=e.category;_method=e.method;_date=e.date;}}
 @override void dispose(){_title.dispose();_amount.dispose();_notes.dispose();super.dispose();}
 @override Widget build(BuildContext context){final cats=ExpenseStore.instance.categories;if(!cats.contains(_category))_category=cats.first;return Scaffold(appBar:AppBar(title:Text(widget.expense==null?'Add expense':'Edit expense')),body:GestureDetector(behavior:HitTestBehavior.translucent,onTap:()=>FocusScope.of(context).unfocus(),child:ListView(padding:const EdgeInsets.all(20),children:[
 TextField(controller:_title,textCapitalization:TextCapitalization.sentences,decoration:const InputDecoration(labelText:'Expense title')),
 const SizedBox(height:13),TextField(controller:_amount,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Amount',prefixText:'₹ ')),
 const SizedBox(height:13),DropdownButtonFormField<String>(value:_category,decoration:const InputDecoration(labelText:'Category'),items:cats.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_category=v??cats.first)),
 const SizedBox(height:13),DropdownButtonFormField<String>(value:_method,decoration:const InputDecoration(labelText:'Payment method'),items:['Cash','UPI','Card','Bank transfer','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_method=v??'Cash')),
 ListTile(contentPadding:EdgeInsets.zero,title:const Text('Expense date'),subtitle:Text('${_date.day}/${_date.month}/${_date.year}'),onTap:()async{final d=await showDatePicker(context:context,initialDate:_date,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)setState(()=>_date=d);}),
 TextField(controller:_notes,maxLines:3,decoration:const InputDecoration(labelText:'Notes (optional)')),const SizedBox(height:22),SizedBox(height:52,child:ElevatedButton(onPressed:_save,child:Text(widget.expense==null?'Save expense':'Update expense')))
 ])));}
 void _save(){final title=_title.text.trim();final amount=double.tryParse(_amount.text.trim());if(title.isEmpty||amount==null||amount<=0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter an expense title and a valid amount.')));return;}final store=ExpenseStore.instance;if(widget.expense==null){store.add(title:title,amount:amount,category:_category,method:_method,date:_date,notes:_notes.text.trim());}else{store.update(widget.expense!,title:title,amount:amount,category:_category,method:_method,date:_date,notes:_notes.text.trim());}Navigator.pop(context,true);}
}
