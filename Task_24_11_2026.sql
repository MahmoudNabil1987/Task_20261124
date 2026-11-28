--Task Page (2)
--1-- Create a new database named "CompanyDB."
create database CompanyDB;

--2--Create a schema named "Sales" within the "CompanyDB" database.
go
create schema Sales;
go
--3--Create a table named "employees" with columns: 
create sequence Sales.employees_seq
    START WITH 1
    INCREMENT BY 1;
    go
    
create table Sales.employees (
employee_id INT PRIMARY KEY 
    default (next value for Sales.employees_seq),
first_name VARCHAR (900),
last_name VARCHAR (900),
salary DECIMAL);
go

alter table Sales.employees add hire_date date;

--Add mock data to this table using Mockaroo.
--Sales.employees.sql

------------------------Task Page (3)--------------------------------
--DATA MANIPULATION Exercises:
--1--Select all columns from the "employees" table.
select * from Sales.employees;
--2--Retrieve only the "first_name" and "last_name" columns from the "employees" table.
select first_name,last_name from Sales.employees;
/*--3--Retrieve "full name" as a one column from "first_name" 
and "last_name" columns from the "employees" table.*/
select first_name||' '||last_name as 'full name' from Sales.employees; 
--4--Show the average salary of all employees. (Use AVG() function)
select avg(salary) 'avg_salary' from Sales.employees; 
--5--Select employees whose salary is greater than 50000.
--update Sales.employees set salary=salary*2;
select * from Sales.employees where salary>50000;
--6--Retrieve employees hired in the year 2020.
select * from Sales.employees where year(hire_date)=2025 ;
--or
select * from Sales.employees where hire_date between '20250101' and '20251231' ;
--7--List employees whose last names start with 'S'.
select * from Sales.employees where upper(last_name) like 'S%';
--8--Display the top 10 highest-paid employees.
select * from Sales.employees order by salary desc
offset 0 rows fetch next 10 rows only;
--or
select top 10* from Sales.employees order by salary desc;
--9--Find employees with salaries between 40000 and 60000.
select * from Sales.employees where salary between 40000 and 60000;
--10--Show employees with names containing the substring 'man'.
select * from Sales.employees where lower(first_name)||' '||lower(last_name) like '%man%';
--11--Display employees with a NULL value in the "hire_date" column.
select * from Sales.employees where hire_date is null;
--12--Select employees with a salary in the set (40000, 45000, 50000).
select * from Sales.employees where salary in (40000, 45000, 50000);
--13--Retrieve employees hired between '2020-01-01' and '2021-01-01'.
select * from Sales.employees where hire_date between '2025-01-01' and '2026-01-01' ;
--14--List employees with salaries in descending order.
select * from Sales.employees order by salary desc;

------------------------Task Page (4)--------------------------------
--15--Show the first 5 employees ordered by "last_name" in ascending order.
select top 5* from Sales.employees order by last_name asc;
--16--Display employees with a salary greater than 55000 and hired in 2020.
select * from Sales.employees where salary >55000 and year(hire_date)=2025;
--17--Select employees whose first name is 'John' or 'Jane'.
select * from Sales.employees where lower(first_name)='jone' or lower(first_name)='jane';
--18--List employees with a salary ≤ 55000 and a hire date after '2022-01-01'.
select * from Sales.employees where salary <= 55000 and hire_date>'20220101';
--19--Retrieve employees with a salary greater than the average salary.
select * from Sales.employees where salary>(select avg(salary)from Sales.employees);
--20--Display the 3rd to 7th highest-paid employees. (Use OFFSET and FETCH)
select * from Sales.employees order by salary desc
offset 2 rows fetch next 5 rows only;
--21--List employees hired after '2021-01-01' in alphabetical order.
select * from Sales.employees where hire_date>'20210101' order by first_name;
--22--Retrieve employees with a salary > 50000 and last name not starting with 'A'.
select * from Sales.employees where salary> 50000 and upper(last_name) not like 'A%';
--or
select * from Sales.employees where salary> 50000 and upper(last_name) like '[B-Z]%';
--or
select * from Sales.employees where salary> 50000 and upper(last_name) like '[^A]%';
--23--Display employees with a salary that is not NULL.
select * from Sales.employees where salary is not null;
--24--Show employees with names containing 'e' or 'i' and a salary > 45000.
select * from Sales.employees where salary > 45000 and 
(lower(first_name)||lower(last_name) like '%e%' or lower(first_name)||lower(last_name) like '%i%');

------------------------Task Page (5)--------------------------------
--25--JOIN-RELATED EXERCISES
--Create a new table named "departments" with columns:
create table Sales.departments
(
department_id INT PRIMARY KEY ,
department_name VARCHAR (900),
manager_id INT references Sales.employees (employee_id)
);
/*26--Assign each employee to a department by creating a "department_id" column in "employees" 
and making it a foreign key referencing "departments".department_id.*/
alter table sales.employees add department_id int;

alter table sales.employees add constraint fk_emp_dept
foreign key (department_id) references Sales.departments(department_id);
--27--Retrieve all employees with their department names (Use INNER JOIN).
select employee_id,first_name,last_name,salary,department_name
from Sales.employees
 join Sales.departments
    on employees.department_id = departments.department_id;
    --or
    select employee_id,first_name,last_name,salary,department_name
    from Sales.employees,Sales.departments
    where employees.department_id = departments.department_id;
--28--Retrieve employees who don’t belong to any department (Use LEFT JOIN and check for NULL).
select employee_id,first_name,last_name,salary
from Sales.employees e
left join Sales.departments d
    on e.department_id = d.department_id
    where d.department_id IS NULL;
--29--Show all departments and their employee count (Use JOIN and GROUP BY).
select d.department_id,d.department_name,count(e.employee_id) as emp_count
  from Sales.departments d
left join Sales.employees e
    on d.department_id = e.department_id
group by d.department_id,d.department_name;
--30--Retrieve the highest-paid employee in each department (Use JOIN and MAX(salary)).
select e.employee_id,e.first_name||' '||e.last_name Full_Name,d.department_name,e.salary
from Sales.employees e
inner join (select department_id,max(salary) max_salary
    from Sales.employees
    where department_id is not null
    group by department_id) dept_max
    on e.department_id = dept_max.department_id
   and e.salary = dept_max.max_salary
inner join Sales.departments d
    on e.department_id = d.department_id;

------------------------Task Page (6)--------------------------------
--part 1 :create a table Employees with columns: Id, FirstName, LastName, Salary.
--table created
--1--Create a stored procedure named GetAllEmployees that selects all rows from Employees
go
create procedure sales.GetAllEmployees
as
begin
   select * from Sales.employees;
end;
go
exec Sales.GetAllEmployees;
/*--2--Create a stored procedure GetHighSalaryEmployees with one 
input parameter @MinSalary which Select all employees with Salary > @MinSalary*/
go
create procedure sales.GetHighSalaryEmployees
    @MinSalary decimal
    as
    begin
    select * from Sales.employees where salary > @MinSalary
 end;
 go
 exec Sales.GetHighSalaryEmployees 5000;
 --or
 exec Sales.GetHighSalaryEmployees @MinSalary=7000;
 go
 --3--Create AddEmployee SP with @FirstName, @LastName, @Salary which Insert a new row into Employees.
 create or alter procedure sales.AddEmployee
    @Employee_id int,
    @FirstName varchar(900),
    @LastName  varchar(900),
    @Salary    decimal
as
begin
    insert into Sales.employees (employee_id,first_name, last_name, salary)
    values (@Employee_id,@FirstName, @LastName, @Salary);
END;
go
exec Sales.AddEmployee 7000,'ahmed','ibrahem',88800;
go
--part 2 :Create a table EmployeeLog(Id, EmployeeId, Action, ActionDate).
create table Sales.EmployeeLog
(id int,EmployeeId int,action varchar(900),ActionDate date);
go
--create AFTER INSERT Trigger which Automatically log when a new employee is added.
create trigger Sales.tr_emp
on Sales.employees
after insert
as
begin
    insert into Sales.EmployeeLog (EmployeeId, Action, ActionDate)
    select i.employee_id,'INSERT',SYSDATETIME() from inserted as i;
end;
go
/*





*/