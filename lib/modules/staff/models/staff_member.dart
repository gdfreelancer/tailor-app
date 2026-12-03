class AttendanceEntry {
 AttendanceEntry({required this.date,required this.status,this.note=''});
 final DateTime date; final String status; final String note;
}
class StaffMember {
 StaffMember({required this.id,required this.name,required this.role,required this.phone,this.email='',this.payType='Monthly',this.payRate=0,DateTime? joiningDate,this.notes='',this.isActive=true})
  : joiningDate=joiningDate??DateTime.now();
 final String id; String name; String role; String phone; String email; String payType; double payRate; DateTime joiningDate; String notes; bool isActive;
 final List<AttendanceEntry> attendance=[];
 int get presentDays=>attendance.where((e)=>e.status=='Present'||e.status=='Half day').length;
}
