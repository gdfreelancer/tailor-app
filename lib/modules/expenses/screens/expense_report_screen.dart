import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../services/expense_store.dart';
class ExpenseReportScreen extends StatefulWidget {const ExpenseReportScreen({super.key});@override State<ExpenseReportScreen> createState()=>_ExpenseReportScreenState();}
class _ExpenseReportScreenState extends State<ExpenseReportScreen>{
 String _period='This month';
 @override Widget build(BuildContext context){
  final now=DateTime.now();final all=ExpenseStore.instance.expenses;
  final start=switch(_period){'Today'=>DateTime(now.year,now.month,now.day),'This week'=>DateTime(now.year,now.month,now.day).subtract(Duration(days:now.weekday-1)),'This month'=>DateTime(now.year,now.month,1),_=>DateTime(2000)};
  final items=all.where((e)=>!e.date.isBefore(start)).toList();final map=<String,double>{};
  for(final e in items){map[e.category]=(map[e.category]??0)+e.amount;}
  final sorted=map.entries.toList()..sort((a,b)=>b.value.compareTo(a.value));final total=items.fold<double>(0,(s,e)=>s+e.amount);
  return Scaffold(appBar:AppBar(title:const Text('Expense report')),body:ListView(padding:const EdgeInsets.all(20),children:[
   DropdownButtonFormField<String>(value:_period,decoration:const InputDecoration(labelText:'Report period'),items:['Today','This week','This month','All time'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>_period=v??'This month')),
   const SizedBox(height:14),Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:AppColors.deepBrown,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('TOTAL RECORDED EXPENSES',style:TextStyle(color:Color(0xFFEAD9C8),fontSize:10)),const SizedBox(height:7),Text('₹${total.toStringAsFixed(2)}',style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.w900)),Text('${items.length} transactions • $_period',style:const TextStyle(color:Color(0xFFEAD9C8),fontSize:11))])),
   const SizedBox(height:22),const Text('By category',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900)),const SizedBox(height:10),
   if(sorted.isEmpty)const Text('No expense data for this period.',style:TextStyle(color:AppColors.muted)),
   ...sorted.map((e)=>Padding(padding:const EdgeInsets.only(bottom:13),child:Column(children:[Row(children:[Expanded(child:Text(e.key,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12))),Text('₹${e.value.toStringAsFixed(2)}',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12))]),const SizedBox(height:7),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:total==0?0:e.value/total,minHeight:7,backgroundColor:AppColors.border,color:AppColors.olive))])))
  ]));
 }
}
