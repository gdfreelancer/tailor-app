import '../models/staff_member.dart';
class StaffStore {
 StaffStore._();static final StaffStore instance=StaffStore._();
 final List<StaffMember> _members=[];
 List<StaffMember> get members=>List.unmodifiable(_members);
 List<StaffMember> get activeMembers=>_members.where((e)=>e.isActive).toList();
 String _id()=>'STF-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';
 StaffMember? find(String id){for(final e in _members){if(e.id==id)return e;}return null;}
 StaffMember add({required String name,required String role,required String phone,String email='',String payType='Monthly',double payRate=0,DateTime? joiningDate,String notes=''}){final e=StaffMember(id:_id(),name:name,role:role,phone:phone,email:email,payType:payType,payRate:payRate,joiningDate:joiningDate,notes:notes);_members.insert(0,e);return e;}
 void update(StaffMember e,{required String name,required String role,required String phone,String email='',String payType='Monthly',double payRate=0,required DateTime joiningDate,String notes='',required bool isActive}){e.name=name;e.role=role;e.phone=phone;e.email=email;e.payType=payType;e.payRate=payRate;e.joiningDate=joiningDate;e.notes=notes;e.isActive=isActive;}
 void markAttendance(StaffMember e,DateTime date,String status,{String note=''}){final d=DateTime(date.year,date.month,date.day);e.attendance.removeWhere((a)=>a.date.year==d.year&&a.date.month==d.month&&a.date.day==d.day);e.attendance.add(AttendanceEntry(date:d,status:status,note:note));e.attendance.sort((a,b)=>b.date.compareTo(a.date));}
 void delete(StaffMember e)=>_members.removeWhere((v)=>v.id==e.id);
}
