create database test;
use test;

create table Customers(
   Customer_ID varchar(10) primary key not null,
   Full_Name varchar(100) not null,
   Phone_Number int unique not null ,
   Email varchar(50) not null ,
   Register_Date datetime default current_timestamp not null
);

create table Internet_Packages(
   Package_ID varchar(10) primary key not null,
   Package_Name varchar(100) not null,
   Max_Speed int check(Max_Speed > 0) not null,
   Monthly_Fee int 
);

create table Subscriptions(
   Subscription_ID varchar(10) primary key not null,
   Customer_ID varchar(10) not null,
   Package_ID varchar(10) not null,
   Start_Date datetime not null,
   End_Date datetime not null,
   Status varchar(10) check(Status in ('Active', 'Expired', 'Cancelled')),
   foreign key (Customer_ID) references Customers(Customer_ID),
   foreign key (Package_ID) references Internet_Packages(Package_ID)
);

create table Support_Tickets(
   Ticket_ID varchar(10) primary key not null,
   Subscription_ID varchar(10) not null,
   Created_Date datetime not null,
   Issue_Content varchar(100) not null,
   Status varchar(10) check(Status in ('Pending', 'Resolved', 'Rejected')),
   foreign key (Subscription_ID) references Subscriptions(Subscription_ID)
);

create table Ticket_Processing_Log(
   Log_ID varchar(10) primary key not null,
   Ticket_ID varchar(10) not null, 
   Action_Detail varchar(100) not null,
   Recorded_At datetime not null,
   Processor varchar(50) not null,
   foreign key (Ticket_ID) references Support_Tickets(Ticket_ID)
);

insert into customers values
('C001','Nguyen Minh Quan',0901112233,'quan.nm@gmail.com','2024-01-10'),
('C002','Tran Bao Chau',0988777666,'chau.tb@yahoo.com','2024-04-15'),
('C003','Le Hoang Kiet',0903334455,'kiet.lh@gmail.com','2025-03-20'),
('C004','Pham Gia Bao',0355556677,'bao.pg@outlook.com','2025-09-01'),
('C005','Hoang Minh Thu',0779998811,'thu.hm@gmail.com','2026-02-01');

insert into Internet_Packages values
('PKG01','Fiber Basic','100','250000'),
('PKG02','Fiber Premium','300','500000'),
('PKG03','Fiber Business','500','1200000'),
('PKG04','Gaming Ultra','1000','2000000'),
('PKG05','Home Economy','50','180000');

insert into Subscriptions values
('SUB101','C001','PKG01','2024-01-10','2025-01-10','Expired'),
('SUB102','C002','PKG02','2024-04-15','2026-04-15','Active'),
('SUB103','C003','PKG01','2025-03-20','2027-03-20','Active'),
('SUB104','C004','PKG04','2025-09-01','2026-09-01','Active'),
('SUB105','C005','PKG05','2026-02-01','2027-02-01','Active');

insert into Support_Tickets values
('TIC901','SUB102','2024-06-01','Mat ket noi internet','Resolved'),
('TIC902','SUB103','2025-05-10','Mang cham vao buoi toi','Pending'),
('TIC903','SUB101','2024-11-15','Loi modem wifi','Resolved'),
('TIC904','SUB104','2025-12-20','Khong vao duoc mang','Rejected'),
('TIC905','SUB105','2026-03-05','Yeu cau nang cap modem','Pending');

INSERT INTO Ticket_Processing_Log (log_id, ticket_id, action_detail, recorded_at, processor) VALUES
('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00:00', 'Staff_01'),
('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30:00', 'Staff_02'),
('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');

update Internet_Packages set Monthly_Fee = Monthly_Fee + (Monthly_Fee * 0.1) where Max_Speed > 300;

delete from Ticket_Processing_Log where Recorded_At < '2025-01-01';

-- phần II

-- câu 1 Liệt kê thông tin các đăng ký có trạng thái 'Active' và có ngày kết thúc trong năm 2027.
select * from Subscriptions where Status = 'Active' and End_Date like('2027%%');

-- câu 2  Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoang' và đăng ký dịch vụ từ năm 2025 trở lại đây.
select Full_Name, Email from customers where Full_Name like('%Hoang%') and Register_Date > '2025-01-01';

-- câu 3  Sắp xếp Monthly_Fee giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
select Monthly_Fee from Internet_Packages order by Monthly_Fee desc limit 3 offset 1;
-- phần III

-- câu 1 Sử dụng LEFT JOIN để hiển thị cả khách hàng chưa có yêu cầu hỗ trợ
select c.Full_Name, i.Package_Name, s.Start_Date, sp.Issue_Content
from customers c
left join Subscriptions s on c.Customer_ID = s.Customer_ID
left join Internet_Packages i on i.Package_ID = s.Package_ID
left join Support_Tickets sp on sp.Subscription_ID = s.Subscription_ID;

-- câu 2 Thống kê số lượng yêu cầu hỗ trợ đã xử lý thành công ('Resolved') cho từng khách hàng Chỉ hiện những khách hàng có số lượng yêu cầu >= 1.
select c.Full_Name, count(st.Ticket_ID) totalsp
from Customers c
join Subscriptions s on c.Customer_ID = s.Customer_ID
join Support_Tickets st on s.Subscription_ID = st.Subscription_ID
where st.Status = 'Resolved'
group by c.Full_Name
having totalsp >= 1;

-- câu 3 Tìm gói cước có số lượng khách hàng đăng ký nhiều nhất.
select i.Package_Name, count(s.Customer_ID) totalsub
from internet_packages i
join Subscriptions s on i.Package_ID = s.Package_ID
group by i.Package_Name
order by totalsub desc
limit 1;
-- phần IV

-- câu 1 Tạo Composite Index tên idx_subscription_status_date trên bảng Subscriptions cho hai cột:
create index idx_subscription_status_date on Subscriptions(status, start_date);

-- câu 2 Tạo View tên vw_customer_package_summary hiển thị:
create view vw_customer_package_summary as 
select c.Full_Name, count(s.Package_ID) Total_Packages, sum(ip.Monthly_Fee) Total_Monthly_Fee
from Customers c
join Subscriptions s on c.Customer_ID = s.Customer_ID
join Internet_Packages ip on s.Package_ID = ip.Package_ID
where s.Status = 'Active'
group by c.Full_Name;

-- phần V 

-- câu 1 Viết Trigger trg_after_ticket_resolved Khi một yêu cầu hỗ trợ chuyển trạng thái sang 'Resolved', tự động thêm một dòng vào Ticket_Processing_Log với nội dung: Issue resolved successfully

-- câu 2  Viết Trigger ngăn chặn việc xóa đăng ký dịch vụ nếu trạng thái đăng ký đang là 'Active'.
delimiter //
create trigger prevent_delete_trigger
before delete on Subscriptions
for each row
begin 
if old.status = 'Active' then 
signal sqlstate '45000'
set message_text = 'can not delete';
end if ;
end //
delimiter ;

-- phần VI

-- câu 1  Viết Procedure sp_check_package_speed

delimiter //
create procedure sp_check_package_speed (
in p_package_id varchar(10),
out p_message varchar(30)
)
begin
declare v_speed int;
select Max_Speed into v_speed from internet_packages
where Package_ID = p_package_id;
if v_speed >= 500 then set p_message = 'High Speed';
else set p_message = 'Normal Speed';
end if ;
end //
delimiter ;
call sp_check_package_speed ('PKG03', @msg);
select @msg;

-- câu 2  Viết Procedure sp_cancel_subscription để hủy một đăng ký dịch vụ.
delimiter //
create procedure sp_cancel_subscription (
in p_subscription_id ,
in p_ticket_id,
out p_message
)
begin

 