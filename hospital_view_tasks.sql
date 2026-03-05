 -- ============================================
-- Hospital Management System - VIEWS Creation Tasks
-- Practice Exercise for Trainees
-- ============================================

USE HospitalManagementSystem;
GO

/*
============================================
INSTRUCTIONS FOR TRAINEES
============================================

Create the following 5 views for the Hospital Management System.
Each view should be named exactly as specified.
Test each view after creation by running: SELECT * FROM [ViewName];

============================================
*/


-- ============================================
-- View 1: ViewHighValuePatients
-- ============================================
/*
Create a view that displays patients who have spent more than $2000 in total,
including their total number of appointments.

Required columns:
- Patient_ID
- Patient full name (first + last)
- Phone number
- Total amount spent
- Total number of appointments

Order by total amount spent (highest first).
*/
create view PatientAm
as
select  p.Patient_ID, p.F_name,p.L_name,p.Phone_no,sum(B.Total_amount) as TotalAmountSpent,
count(A.APPT_ID) as TotalAppointment
from PATIENT p
join BILLING B on p.Patient_ID=B.Patient_ID
join APPOINTMENT A on A.Patient_ID=p.Patient_ID
group by p.Patient_ID, p.F_name,p.L_name,p.Phone_no
having sum(B.Total_amount)>2000

select *from PatientAm
order by TotalAmountSpent desc



-- ============================================
-- View 2: ViewDoctorWorkload
-- ============================================
/*
Create a view that lists each doctor along with their total number of completed 
appointments and their average appointment revenue.

Required columns:
- Doctor_ID
- Doctor name
- Specialization
- Department name
- Total completed appointments
- Average revenue per appointment

Order by total completed appointments (highest first).
*/
create view ViewDoctorWorkload
as
select d.Doctor_ID,d.Name,d.Specialization,dep.Dept_name,count(A.APPT_ID) as TotalCompletedAppointment,
avg(B.Total_amount)as AvgRevenue
from DOCTOR d
join DEPARTMENT dep on dep.Dept_ID=d.Dept_ID
join APPOINTMENT A on A.Doctor_ID=d.Doctor_ID
join BILLING B on B.APPT_ID=A.APPT_ID
where A.Status='Completed'
group by d.Doctor_ID,d.Name,d.Specialization,dep.Dept_name

select* from ViewDoctorWorkload
order by TotalCompletedAppointment desc




-- ============================================
-- View 3: ViewPendingBills
-- ============================================
/*
Create a view showing all unpaid bills (status = 'Pending' or 'Overdue'),
grouped by payment status and ordered by due date.

Required columns:
- Bill_ID
- Patient full name
- Patient phone number
- Bill amount
- Payment status
- Due date
- Days overdue (difference between due date and current date)

Order by due date (oldest first).
*/


 create view ViewPendingBills
 as
select B.Bill_ID,P.F_name, P.L_name,P.Phone_no,B.Total_amount AS BillAmount,B.Payment_status,B.Due_date,
DATEDIFF(DAY, B.Due_date, GETDATE()) AS DaysOverdue
from BILLING B
join PATIENT P on P.Patient_ID = B.Patient_ID
where B.Payment_status IN ('Pending', 'Overdue')

select* from ViewPendingBills
order by Due_date asc
-- ============================================
-- View 4: ViewServiceUtilization
-- ============================================
/*
Create a view summarizing service usage by department: 
total times each service was used and total revenue generated.

Required columns:
- Department name
- Service name
- Service type
- Unit price
- Times used (count of appointments using this service)
- Total revenue generated from this service

Only include services that have been used at least once.
Order by department name, then by total revenue (highest first).
*/

CREATE VIEW ViewServiceUtilization
AS
SELECT d.Dept_name, s.Service_name, s.Service_type,s.Unit_price,COUNT(a.APPT_ID) AS TimesUsed,SUM(a.Subtotal) AS TotalRevenue
FROM SERVICE s
JOIN DEPARTMENT d ON d.Dept_ID = s.Dept_ID
JOIN APP_SERVICE a ON a.Service_ID = s.Service_ID
GROUP BY d.Dept_name,s.Service_name,s.Service_type,s.Unit_price
HAVING COUNT(a.APPT_ID) >= 1;

SELECT *
FROM ViewServiceUtilization
ORDER BY Dept_name, TotalRevenue DESC;

-- ============================================
-- View 5: ViewAppointmentSchedule
-- ============================================
/*
Create a view showing all scheduled appointments along with patient contact details,
doctor information, and billing status.

Required columns:
- Appointment ID
- Appointment date
- Appointment time
- Patient full name
- Patient phone number
- Doctor name
- Department name
- Appointment type
- Payment status from billing

Only include appointments with status = 'Scheduled'.
Order by appointment date and time.
*/

CREATE VIEW ViewAppointmentSchedule
AS
SELECT A.APPT_ID AS AppointmentID, A.Date AS AppointmentDate,  A.Time AS AppointmentTime, P.F_name , P.L_name , P.Phone_no,
D.Name AS DoctorName, Dep.Dept_name,A.Appointment_type,B.Payment_status
FROM APPOINTMENT A
JOIN PATIENT P  ON P.Patient_ID = A.Patient_ID
JOIN DOCTOR D ON D.Doctor_ID = A.Doctor_ID
JOIN DEPARTMENT Dep ON Dep.Dept_ID = D.Dept_ID
LEFT JOIN BILLING B ON B.APPT_ID = A.APPT_ID
WHERE A.Status = 'Scheduled'

SELECT *
FROM ViewAppointmentSchedule
ORDER BY AppointmentDate, AppointmentTime;

-- ============================================
-- TESTING YOUR VIEWS
-- ============================================
/*
After creating each view, test it with:

SELECT * FROM ViewHighValuePatients;
SELECT * FROM ViewDoctorWorkload;
SELECT * FROM ViewPendingBills;
SELECT * FROM ViewServiceUtilization;
SELECT * FROM ViewAppointmentSchedule;

Make sure the results match the requirements!
*/


-- ============================================
-- END OF VIEW CREATION TASKS
-- ============================================
