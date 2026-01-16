drop database if exists miniproject4;
create database miniproject4;
use miniproject4;

CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5),
('SV03', 'SB02', 3.0);

-- cau 1
drop trigger if exists tg_CheckScore;
delimiter $$
create trigger tg_CheckScore
before insert on Grades
for each row
begin
    if new.Score < 0 then set new.Score = 0;
		elseif new.Score > 10 then set new.Score = 10;
    end if;
end$$
delimiter ;


-- cau 2
start transaction;
insert into Students(StudentID, FullName)
values ('SV02', 'Ha Bich Ngoc');
update Students set TotalDebt = 5000000 where StudentID = 'SV02';
commit;


-- cau 3
drop trigger if exists tg_LogGradeUpdate;
delimiter $$
create trigger tg_LogGradeUpdate 
after update on Grades 
for each row 
begin
	if not (old.Score <=> new.Score) then
        insert into GradeLog (StudentID, OldScore, NewScore, ChangeDate)
        values (old.StudentID, old.Score, new.Score, now());
    end if;
end $$
delimiter ;


-- cau 4
drop procedure if exists sp_PayTuition;
delimiter $$
create procedure sp_PayTuition()
begin
	declare v_debt decimal(10,2);
    start transaction;
    update Students set TotalDebt = TotalDebt - 2000000 where StudentID = 'SV01';
    select TotalDebt into v_debt from Students where StudentID = 'SV01' for update;
	if v_debt < 0 then
		rollback;
	else
		commit;
	end if;
end $$
delimiter ;

call sp_PayTuition();



-- cau 5
drop trigger if exists tg_PreventPassUpdate;
delimiter $$
create trigger tg_PreventPassUpdate
before update on Grades
for each row 
begin
	if (old.Score >= 4.0) then 
		signal sqlstate '45000' set message_text = 'Không được phép sửa điểm nữa';
	end if;
end $$
delimiter ;



-- cau 6
drop procedure if exists sp_DeleteStudentGrade;
delimiter $$
create procedure sp_DeleteStudentGrade(in p_StudentID char(5), in p_SubjectID char(5))
begin 
	declare v_oldScore decimal(4,2);
	start transaction;
	select Score into v_oldScore from Grades where StudentID = p_StudentID and SubjectID = p_SubjectID for update;
    insert into GradeLog(StudentID, OldScore, NewScore, ChangeDate)
    values (p_StudentID, v_oldscore, null, now());
    delete from Grades where StudentID = p_StudentID and SubjectID = p_SubjectID;
    if row_count() = 0 then
        rollback;
    else
        commit;
    end if;
end $$
delimiter ;

call sp_DeleteStudentGrade('SV03', 'SB02');








