import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../models/staff_member.dart';
import '../services/staff_store.dart';
import 'staff_form_screen.dart';
import 'staff_details_screen.dart';
class StaffDashboardScreen extends StatefulWidget{const StaffDashboardScreen({super.key});@override State<StaffDashboardScreen> createState()=>_StaffDashboardScreenState();}
class _StaffDashboardScreenState extends State<StaffDashboardScreen>{
 String _query='';String _filter='All';
 Future<void> _add()async{final r=await Navigator.push(context,MaterialPageRoute(builder:(_)=>const StaffFormScreen()));if(r==true&&mounted)setState((){});}
 @override Widget build(BuildContext context){final s=StaffStore.instance;final rows=s.members.where((e)=>(e.name.toLowerCase().contains(_query.toLowerCase())||e.role.toLowerCase().contains(_query.toLowerCase()))&&(_filter=='All'||(_filter=='Active'?e.isActive:!e.isActive))).toList();return Scaffold(appBar:AppBar(title:const Text('Staff management')),floatingActionButton:FloatingActionButton.extended(onPressed:_add,backgroundColor:AppColors.brown,icon:const FaIcon(FontAwesomeIcons.userPlus,color:Colors.white,size:14),label:const Text('Add staff',style:TextStyle(color:Colors.white))),body:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,100),children:[
 Row(children:[Expanded(child:_metric('Total staff',s.members.length.toString(),FontAwesomeIcons.users)),Expanded(child:_metric('Active',s.activeMembers.length.toString(),FontAwesomeIcons.userCheck)),Expanded(child:_metric('Inactive',(s.members.length-s.activeMembers.length).toString(),FontAwesomeIcons.userSlash))]),
 const SizedBox(height:14),TextField(decoration:const InputDecoration(prefixIcon:FaIcon(FontAwesomeIcons.magnifyingGlass,size:14),hintText:'Search staff'),onChanged:(v)=>setState(()=>_query=v)),
 const SizedBox(height:10),Wrap(spacing:7,children:['All','Active','Inactive'].map((v)=>ChoiceChip(label:Text(v),selected:_filter==v,onSelected:(_)=>setState(()=>_filter=v))).toList()),
 const SizedBox(height:12),if(rows.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('No staff members found. Add your first team member.',textAlign:TextAlign.center,style:TextStyle(color:AppColors.muted))),
 ...rows.map((e)=>Padding(padding:const EdgeInsets.only(bottom:8),child:ListTile(tileColor:AppColors.surface,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15),side:const BorderSide(color:AppColors.border)),leading:CircleAvatar(backgroundColor:AppColors.background,child:const FaIcon(FontAwesomeIcons.userTie,color:AppColors.brown,size:15)),title:Text(e.name,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900)),subtitle:Text('${e.role} • ${e.phone}',style:const TextStyle(fontSize:10,color:AppColors.muted)),trailing:FaIcon(FontAwesomeIcons.circle,size:9,color:e.isActive?AppColors.success:AppColors.muted),onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>StaffDetailsScreen(member:e)));if(mounted)setState((){});}))),
 ]));}
 Widget _metric(String label,String value,FaIconData icon)=>Container(margin:const EdgeInsets.only(right:6),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:AppColors.surface,borderRadius:BorderRadius.circular(13),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[FaIcon(icon,size:13,color:AppColors.brown),const SizedBox(height:6),Text(value,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(fontSize:9,color:AppColors.muted))]));
}
