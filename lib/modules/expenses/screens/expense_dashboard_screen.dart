import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../services/expense_store.dart';
import 'expense_form_screen.dart';
import 'expense_details_screen.dart';
import 'expense_report_screen.dart';
import 'expense_categories_screen.dart';

class ExpenseDashboardScreen extends StatefulWidget{const ExpenseDashboardScreen({super.key});@override State<ExpenseDashboardScreen> createState()=>_ExpenseDashboardScreenState();}
class _ExpenseDashboardScreenState extends State<ExpenseDashboardScreen>{
 Future<void> _add()async{final r=await Navigator.push(context,MaterialPageRoute(builder:(_)=>const ExpenseFormScreen()));if(r==true&&mounted)setState((){});}
 @override Widget build(BuildContext context){final s=ExpenseStore.instance;final rows=s.expenses;return Scaffold(appBar:AppBar(title:const Text('Expenses'),actions:[IconButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ExpenseCategoriesScreen())).then((_){if(mounted)setState((){});}),icon:const FaIcon(FontAwesomeIcons.layerGroup,size:16))]),floatingActionButton:FloatingActionButton.extended(onPressed:_add,backgroundColor:AppColors.brown,icon:const FaIcon(FontAwesomeIcons.plus,color:Colors.white,size:14),label:const Text('Add expense',style:TextStyle(color:Colors.white))),body:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,100),children:[
 Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:const LinearGradient(colors:[AppColors.deepBrown,AppColors.brown]),borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('TOTAL EXPENSES',style:TextStyle(color:Color(0xFFEAD9C8),fontSize:10,letterSpacing:1.2)),const SizedBox(height:8),Text('₹${s.total.toStringAsFixed(2)}',style:const TextStyle(color:Colors.white,fontSize:27,fontWeight:FontWeight.w900)),Text('${rows.length} recorded entries',style:const TextStyle(color:Color(0xFFEAD9C8),fontSize:11))])),
 const SizedBox(height:14),Row(children:[Expanded(child:_shortcut('Expense report',FontAwesomeIcons.chartPie,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ExpenseReportScreen())).then((_){if(mounted)setState((){});}))),const SizedBox(width:9),Expanded(child:_shortcut('Categories',FontAwesomeIcons.layerGroup,()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ExpenseCategoriesScreen())).then((_){if(mounted)setState((){});}))) ]),
 const SizedBox(height:22),const Text('Recent expenses',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900)),const SizedBox(height:8),
 if(rows.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('No expenses yet. Add rent, materials, utilities or other shop costs.',textAlign:TextAlign.center,style:TextStyle(color:AppColors.muted,fontSize:12))),
 ...rows.map((e)=>Padding(padding:const EdgeInsets.only(bottom:8),child:ListTile(tileColor:AppColors.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15)),leading:CircleAvatar(backgroundColor:AppColors.background,child:const FaIcon(FontAwesomeIcons.receipt,color:AppColors.brown,size:14)),title:Text(e.title,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800)),subtitle:Text('${e.category} • ${e.date.day}/${e.date.month}/${e.date.year}',style:const TextStyle(fontSize:10,color:AppColors.muted)),trailing:Text('₹${e.amount.toStringAsFixed(0)}',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:12)),onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>ExpenseDetailsScreen(expense:e)));if(mounted)setState((){});}))),
 ]));}
 Widget _shortcut(String t,FaIconData i,VoidCallback f)=>InkWell(onTap:f,borderRadius:BorderRadius.circular(14),child:Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(14),border:Border.all(color:AppColors.border)),child:Row(children:[FaIcon(i,size:14,color:AppColors.brown),const SizedBox(width:8),Expanded(child:Text(t,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800)))])));
}
