	CREATE TABLE Customer (
		customer_id varchar(5) primary key not null,
		customer_full_name varchar(100) not null,
		customer_email varchar(100) unique not null,
		customer_phone varchar(15) not null,
		customer_address varchar(255) not null
	);

	CREATE TABLE Room (
		room_id varchar(5) primary key not null,
		room_type varchar(50) not null,
		room_price decimal(10,2) not null,
		room_status varchar(20) not null,
		room_area int not null
	);

	CREATE TABLE Booking (
		booking_id  serial  primary key not null,
		customer_id varchar(5) references Customer(customer_id) not null,
		room_id varchar(5) references Room(room_id) not null,
		check_in_date date not null,
		check_out_date date not null,
		total_amount decimal(10,2)
	);

	CREATE TABLE Payment (
		payment_id serial primary key not null,
		booking_id int references Booking(booking_id) not null,
		payment_method varchar(50) not null,
		payment_date date not null,
		payment_amount decimal(10,2)
	);
	
	INSERT INTO Customer(customer_id,customer_full_name,customer_email,customer_phone,customer_address) values 
	('C001','Nguyen Anh Tu','tu.nguyen@example.com','0912345678','Hanoi, Vietnam'),
	('C002','Tran Thi Mai','mai.tran@example.com','0923456789','Ho Chi Minh, Vietnam'),
	('C003','Le Minh Hoang','hoang.le@example.com','0934567890','Danang, Vietnam'),
	('C004','Pham Hoang Nam','nam.pham@example.com','0945678901','Hue, Vietnam'),
	('C005','Vu Minh Thu','thu.vu@example.com','0956789012','Hai Phong, Vietnam');

	INSERT INTO Room (room_id,room_type,room_price,room_status,room_area) values
	('R001','Single','100.0','Available','25'),
	('R002','Double','150.0','Booked','40'),
	('R003','Suite','250.0','Available','60'),
	('R004','Single','120.0','Booked','30'),
	('R005','Double','160.0','Available','35');

	INSERT INTO Booking (booking_id,customer_id,room_id,check_in_date,check_out_date,total_amount) values 
	('1','C001','R001','2025-03-01','2025-03-05','400.0'),
	('2','C002','R002','2025-03-02','2025-03-06','600.0'),
	('3','C003','R003','2025-03-03','2025-03-07','1000.0'),
	('4','C004','R004','2025-03-04','2025-03-08','480.0'),
	('5','C005','R005','2025-03-05','2025-03-09','800.0');

	INSERT INTO Payment (payment_id,booking_id,payment_method,payment_date,payment_amount) values
	('1','1','Cash','2025-03-05','400.0'),
	('2','2','Credit Card','2025-03-06','600.0'),
	('3','3','Bank Transfer','2025-03-07','1000.0'),
	('4','4','Cash','2025-03-08','480.0'),
	('5','5','Credit Card','2025-03-09','800.0');

--Viết câu lệnh UPDATE để cập nhật lại total_amount trong bảng Booking theo công thức: total_amount = room_price * (số ngày lưu trú).
		UPDATE Booking b
		SET total_amount =r.room_price * (b.check_out_date - b.check_in_date)
		FROM Room r
		WHERE b.room_id = r.room_id
  		AND r.room_status = 'Booked'
  		AND b.check_in_date < CURRENT_DATE;
		  select * from Booking;
--Viết câu lệnh DELETE để xóa các thanh toán
	DELETE FROM Payment 
	WHERE payment_method = 'Cash' AND payment_amount < '500';
--Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địa chỉ được sắp xếp theo họ tên khách hàng tăng dần.
	SELECT * FROM Customer ORDER BY customer_full_name asc;
--Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diện tích phòng, sắp xếp theo giá phòng giảm dần.
	SELECT room_id,room_type,room_price,room_area
	FROM Room ORDER BY room_price desc;
--Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tên khách hàng, mã phòng, ngày nhận phòng và ngày trả phòng.
	SELECT 
		c.customer_id,
		c.customer_full_name,
		b.room_id,
		b.check_in_date,
		b.check_out_date
	FROM Customer c
	JOIN Booking b on c.customer_id = b.customer_id;

--Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng, họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán giảm dần.
	SELECT 
		c.customer_id,
		c.customer_full_name,
		p.payment_method,
		p.payment_amount
	FROM Customer c
	JOIN Booking b on c.customer_id = b.customer_id
	JOIN  Payment p on b.booking_id = p.booking_id 
	ORDER BY payment_amount DESC;

--Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer được sắp xếp theo tên khách hàng.
	SELECT * FROM Customer ORDER BY customer_full_name DESC LIMIT 3 OFFSET 1;
--Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toán trên 1000, gồm mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.
	SELECT
		c.customer_id,
       c.customer_full_name,
       COUNT(b.booking_id) AS total_rooms
	FROM Booking b
	JOIN Customer c ON b.customer_id = c.customer_id
	JOIN Payment p ON b.booking_id = p.booking_id
	GROUP BY c.customer_id, c.customer_full_name
	HAVING COUNT(b.booking_id) >= 2
   AND SUM(p.payment_amount) > 1000;
   
	
--Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 và có ít nhất 3 khách hàng đặt, gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán.
	SELECT 
		r.room_id,
		r.room_type,
		r.room_price,
		COUNT(b.customer_id) as total_customer,
		SUM (b.total_amount)  as total_paid
 	FROM Room r
	JOIN Booking b on r.room_id = b.room_id 
		GROUP BY
		r.room_id,
		r.room_type,
		r.room_price
	HAVING COUNT (b.customer_id) >=3 
	AND SUM(b.total_amount) < '1000';

--Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000, gồm mã khách hàng, họ tên khách hàng, mã phòng, tổng số tiền thanh toán.
	SELECT 
		c.customer_id,
		c.customer_full_name,
		r.room_id,
		b.total_amount
	FROM Customer c
	JOIN Booking b on c.customer_id = b.customer_id
	JOIN Room r on b.room_id = r.room_id 
	WHERE total_amount>'1000';
--Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" hoặc địa chỉ (address) ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.
	
	SELECT 
		customer_id,customer_full_name,customer_email,customer_phone
		FROM Customer WHERE customer_full_name ilike '%Minh%' 
		OR customer_address ilike '%Hanoi' order by customer_full_name asc;
--Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giá phòng giảm dần. Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).

	SELECT 
		room_id,room_type,room_price
	FROM Room ORDER BY room_price desc limit 5 offset 5;

--	Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiện ngày nhận phòng nhỏ hơn ngày 2025-03-10. Cần hiển thị các thông tin sau: Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng
	CREATE OR REPLACE VIEW view_customer_room AS
	SELECT 
		r.room_id,
		r.room_type,
		c.customer_id,
		c.customer_full_name
	FROM Room r
	JOIN Booking b  on r.room_id = b.room_id
	JOIN Customer c on b.customer_id = c.customer_id
	WHERE b.check_in_date <'2025-03-10';
-- Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với điều kiện diện tích phòng lớn hơn 30 m². Cần hiển thị các thông tin sau: Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng
	CREATE OR REPLACE VIEW view_customer_rooms AS
	SELECT 
		c.customer_id,
		c.customer_full_name,
		r.room_id,
		r.room_area
	FROM Customer c
	JOIN Booking b on c.customer_id = b.customer_id
	JOIN Room r on b.room_id = r.room_id
	WHERE r.room_area >30;
	
--Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking. Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với nội dung “Ngày đặt phòng không thể sau ngày trả phòng được !” và hủy thao tác chèn dữ liệu vào bảng.

	