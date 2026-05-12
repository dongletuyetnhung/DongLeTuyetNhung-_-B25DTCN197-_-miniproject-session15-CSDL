create database EXAMPRACTICE;
use EXAMPRACTICE;

create table students (
student_id varchar(5) primary key ,
full_name varchar(50) not null,
total_debt decimal(10,2) default 0
);

create table subjects (
subject_id varchar(5) primary key,
subject_name varchar(50) not null,
credits int check( credits > 0 )
);

create table grades (
student_id varchar(5) ,
subject_id varchar(5) ,
score decimal(4,2) check ( score between 0 and 10), 
primary key (student_id, subject_id),
foreign key (student_id) references  students (student_id),
foreign key (subject_id) references subjects (subject_id)
);

create table grade_log (
log_id int primary key auto_increment,
student_id varchar(5),
old_score decimal(4,2),
new_score decimal (4,2),
change_date datetime default current_timestamp,
foreign key (student_id) references  students (student_id)
);

INSERT INTO students (student_id, full_name, total_debt)
 VALUES 
('SV01', 'Nguyen Van An', 3500000.00),
('SV02', 'Ha Bich Ngoc', 5000000.00),
('SV03', 'Tran Minh Hoang', 0.00),
('SV04', 'Le Thu Thao', 1200000.00),
('SV05', 'Pham Quoc Bao', 0.00);

INSERT INTO subjects (subject_id, subject_name, credits)
 VALUES 
('CS01', 'Lap trinh C', 3),
('CS02', 'Co so du lieu', 4),
('CS03', 'Cau truc du lieu', 3),
('CS04', 'Lap trinh Web', 3),
('CS05', 'Mang may tinh', 3);

INSERT INTO grades (student_id, subject_id, score) 
VALUES 
('SV01', 'CS01', 8.5),
('SV01', 'CS02', 7.0),
('SV03', 'CS01', 9.0),
('SV03', 'CS03', 6.5),
('SV04', 'CS02', 8.0);

INSERT INTO grade_log (student_id, old_score, new_score, change_date) VALUES 
('SV01', 5.0, 8.5, '2026-05-10 08:30:00');

-- câu 1
DELIMITER //
create trigger  tg_check_score 
before insert on grades
for each row
begin
if new. score < 0 then 
set new. score = 0;
end if ;

if new. score > 10 then 
set new. score = 10;
end if;

end //
DELIMITER ;

-- câu 2
start transaction;
insert into students (student_id, full_name)
values 
('SV02','Ha Bich Ngoc');
update students 
set total_debt = 5000000
where student_id = 'SV02';
commit;
rollback;

-- câu 3
DELIMITER //
create trigger  tg_log_grade_update 
after update on grades 
for each row
begin
insert into grade_log (student_id, old_score, new_score, chage_date )
values 
(old.student_id, old. score, new. score, now());
end //
DELIMITER ;

-- câu 4 
DELIMITER //
create procedure  sp_pay_tuition()
begin
declare v_total_debt decimal(10,2);
start transaction;
select total_debt into v_total_debt from students ;
update students
set total_debt = v_total_debt - 2000000
where student_id = 'SV01';

if total_debt < 0 then 
rollback;
else 
commit;
end if;
end //
DELIMITER ;

-- câu 5
DELIMITER //
create trigger tg_prevent_pass_update
before update on grades 
for each row
begin 
if old. score > 4.0 then 
rollback;
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lôi: điểm không thể lớn hơn 4.0';
end if;
end //
DELIMITER ;