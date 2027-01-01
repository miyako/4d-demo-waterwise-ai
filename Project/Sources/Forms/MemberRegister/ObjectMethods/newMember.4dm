var $window : Integer
$window:=Open form window("MemberEdit"; Plain form window)
DIALOG("MemberEdit"; New object("memberID"; 0))
CLOSE WINDOW($window)
Member_Refresh(Form)
