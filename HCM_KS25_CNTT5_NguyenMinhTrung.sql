CREATE DATABASE QLSinhVien;
USE QLSinhVien;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);
-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);
-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO Course (CourseID, CourseName, Credits) VALUES ('CS101', 'C Programming', 3), 
('CS102', 'Database Management', 4),
 ('BA201', 'Principles of Marketing', 3), 
('ACC301', 'Financial Accounting', 3),
 ('CS103', 'Java Programming', 4); 

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
-- Sinh viên IT học lập trình và cơ sở dữ liệu
('S00001', 'CS101', 8.5),
('S00001', 'CS102', 7.0),
('S00002', 'CS101', 9.0),
('S00002', 'CS103', 8.0),
('S00005', 'CS102', 6.5),
('S00008', 'CS101', 7.5),

-- Sinh viên BA học Marketing
('S00003', 'BA201', 8.0),
('S00006', 'BA201', 7.5),

-- Sinh viên ACC học Kế toán
('S00004', 'ACC301', 9.5),
('S00007', 'ACC301', 8.0);

-- Phần A: Cơ bản
-- Câu 1: Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
CREATE VIEW ViewStudentBasic AS
SELECT StudentID, FullName, DeptName FROM Department d
JOIN Student s ON s.DeptID = d.DeptID;

SELECT * FROM ViewStudentBasic;

-- Câu 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
CREATE INDEX idxFullName ON Student (fullname);

-- Câu 3: Viết Stored Procedure GetStudentsIT (không có tham số).
-- Chức năng: Hiển thị toàn bộ sinh viên thuộc khoa "Information Technology" trong bảng Student kết hợp với DeptName từ bảng Department.
-- Yêu cầu: Gọi procedure bằng lệnh CALL để kiểm tra.
DELIMITER //
CREATE PROCEDURE GetStudentsIT ()
BEGIN
	SELECT * FROM Student s 
    JOIN Department d ON d.DeptID = s.DeptID
    WHERE DeptName = 'Information Technology';
END //
DELIMITER ;

CALL GetStudentsIT();

-- Phần B: Khá
-- Câu 4:
-- a) Tạo View ViewStudentCountByDept hiển thị: DeptName, TotalStudents (số lượng sinh viên của mỗi khoa).
CREATE VIEW ViewStudentCountByDept AS
SELECT d.DeptName, COUNT(s.StudentID) AS TotalStudents FROM Student s
JOIN department d ON d.DeptID = s.DeptID
GROUP BY s.DeptID;
-- b) Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
SELECT MAX(TotalStudents) FROM ViewStudentCountByDept;

-- Câu 5:
-- a) Viết Stored Procedure GetTopScoreStudent với tham số: IN varCourseID VARCHAR(6).
-- Chức năng: Hiển thị sinh viên có điểm cao nhất trong môn học được truyền vào.
DROP PROCEDURE IF EXISTS GetTopScoreStudent;
DELIMITER //
CREATE PROCEDURE GetTopScoreStudent (IN varCourseID VARCHAR(6))
BEGIN
	DECLARE IDCourse VARCHAR(6);
	-- Từ tên môn học được truyền vào tìm id môn học 
	SELECT 
		CourseId
	INTO IDCourse FROM
		Course
	WHERE
		CourseID = varCourseID;
    -- enrollments tìm id đó gom nhóm lại và tìm max
	SELECT * FROM Student s 
    JOIN Enrollment e ON e.StudentId = s.StudentId 
    JOIN Course c ON c.courseID = e.courseID
    WHERE e.score = (SELECT MAX(e1.score) FROM enrollment e1 WHERE IDCourse = e1.courseID);
END //
DELIMITER ;
-- b) Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn "Database Systems" (C00001).
CALL GetTopScoreStudent ('CS102'); -- Do trong đề yêu cầu là khóa database system nhưng trong dữ liệu được cung cấp chỉ có Database Management với id CS102
-- Nên em dùng tạm môn CS102 để gọi

-- PHẦN C – GIỎI (3đ)
-- Câu 6: Quản lý việc cập nhật điểm cho môn Database Systems (C00001) theo các quy tắc sau:
-- Chỉ cho phép cập nhật điểm cho sinh viên thuộc khoa IT.
-- Nếu điểm mới truyền vào > 10 → tự động gán lại = 10.
-- Việc cập nhật phải thực hiện thông qua Stored Procedure.
-- Dữ liệu cập nhật phải đảm bảo không vi phạm điều kiện của View.

-- a) Tạo VIEW: Tạo View ViewITEnrollmentDB hiển thị các sinh viên thuộc khoa IT đăng ký môn C00001. View phải có ràng buộc WITH CHECK OPTION.
-- Do không đồng nhất dữ liệu nên em dùng Database Management với id CS102
CREATE VIEW ViewITEnrollmentDB AS
SELECT s.StudentID, s.FullName, s.Gender, s.BirthDate, d.DeptID, d.DeptName, c.CourseID, c.CourseName, c.Credits FROM Student s 
JOIN Department d ON s.DeptID = d.DeptID
JOIN Enrollment e ON e.StudentId = s.StudentId 
JOIN Course c ON c.courseID = e.courseID
WHERE c.CourseID = 'CS102' AND d.DeptID = 'IT'
WITH CHECK OPTION;
-- b) Viết Stored Procedure: Tạo thủ tục UpdateScoreITDB với các tham số:
-- IN varStudentID VARCHAR(6)
-- INOUT inoutNewScore DECIMAL(4,2)
-- Xử lý: Nếu inoutNewScore > 10 → gán lại = 10. Thực hiện cập nhật điểm thông qua View ViewITEnrollmentDB.
DELIMITER //
CREATE PROCEDURE 

DELIMITER ;
-- c) GỌI THỦ TỤC: Viết lệnh CALL để kiểm tra thủ tục:
-- Khai báo biến session để nhận giá trị INOUT.
-- Gọi thủ tục để cập nhật điểm cho một sinh viên bất kỳ thuộc khoa IT.
-- Sau khi gọi: Hiển thị lại giá trị điểm mới và kiểm tra dữ liệu trong View ViewITEnrollmentDB.


