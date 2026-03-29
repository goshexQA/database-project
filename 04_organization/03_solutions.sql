-- Задача 1: Все подчинённые Ивану Иванову (рекурсия) + проекты и задачи
WITH RECURSIVE subordinates AS (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID
    FROM Employees WHERE EmployeeID = 1
    UNION ALL
    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    INNER JOIN subordinates s ON e.ManagerID = s.EmployeeID
),
employee_projects AS (
    SELECT e.EmployeeID, STRING_AGG(DISTINCT p.ProjectName, ', ' ORDER BY p.ProjectName) AS project_names
    FROM subordinates e
    LEFT JOIN Tasks t ON e.EmployeeID = t.AssignedTo
    LEFT JOIN Projects p ON t.ProjectID = p.ProjectID
    WHERE p.ProjectName IS NOT NULL
    GROUP BY e.EmployeeID
),
employee_tasks AS (
    SELECT e.EmployeeID, STRING_AGG(t.TaskName, ', ' ORDER BY t.TaskName) AS task_names
    FROM subordinates e
    LEFT JOIN Tasks t ON e.EmployeeID = t.AssignedTo
    WHERE t.TaskName IS NOT NULL
    GROUP BY e.EmployeeID
)
SELECT 
    s.EmployeeID,
    s.Name AS EmployeeName,
    s.ManagerID,
    d.DepartmentName,
    r.RoleName,
    ep.project_names AS ProjectNames,
    et.task_names AS TaskNames
FROM subordinates s
JOIN Departments d ON s.DepartmentID = d.DepartmentID
JOIN Roles r ON s.RoleID = r.RoleID
LEFT JOIN employee_projects ep ON s.EmployeeID = ep.EmployeeID
LEFT JOIN employee_tasks et ON s.EmployeeID = et.EmployeeID
ORDER BY s.Name;

-- Задача 2: + количество задач и прямых подчинённых
WITH RECURSIVE subordinates AS (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID
    FROM Employees WHERE EmployeeID = 1
    UNION ALL
    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    INNER JOIN subordinates s ON e.ManagerID = s.EmployeeID
),
employee_projects AS (
    SELECT e.EmployeeID, STRING_AGG(DISTINCT p.ProjectName, ', ' ORDER BY p.ProjectName) AS project_names
    FROM subordinates e
    LEFT JOIN Tasks t ON e.EmployeeID = t.AssignedTo
    LEFT JOIN Projects p ON t.ProjectID = p.ProjectID
    WHERE p.ProjectName IS NOT NULL
    GROUP BY e.EmployeeID
),
employee_tasks AS (
    SELECT e.EmployeeID, STRING_AGG(t.TaskName, ', ' ORDER BY t.TaskName) AS task_names, COUNT(t.TaskID) AS total_tasks
    FROM subordinates e
    LEFT JOIN Tasks t ON e.EmployeeID = t.AssignedTo
    GROUP BY e.EmployeeID
),
direct_subordinates AS (
    SELECT ManagerID, COUNT(*) AS sub_count
    FROM Employees
    WHERE ManagerID IN (SELECT EmployeeID FROM subordinates)
    GROUP BY ManagerID
)
SELECT 
    s.EmployeeID,
    s.Name AS EmployeeName,
    s.ManagerID,
    d.DepartmentName,
    r.RoleName,
    ep.project_names AS ProjectNames,
    et.task_names AS TaskNames,
    et.total_tasks AS TotalTasks,
    COALESCE(ds.sub_count, 0) AS TotalSubordinates
FROM subordinates s
JOIN Departments d ON s.DepartmentID = d.DepartmentID
JOIN Roles r ON s.RoleID = r.RoleID
LEFT JOIN employee_projects ep ON s.EmployeeID = ep.EmployeeID
LEFT JOIN employee_tasks et ON s.EmployeeID = et.EmployeeID
LEFT JOIN direct_subordinates ds ON s.EmployeeID = ds.ManagerID
ORDER BY s.Name;

-- Задача 3: Менеджеры с подчинёнными (все уровни) + общее количество подчинённых
WITH RECURSIVE emp_tree AS (
    SELECT EmployeeID, ManagerID, EmployeeID AS root_id
    FROM Employees
    UNION ALL
    SELECT e.EmployeeID, e.ManagerID, et.root_id
    FROM Employees e
    INNER JOIN emp_tree et ON e.ManagerID = et.EmployeeID
),
manager_subordinates_count AS (
    SELECT root_id AS manager_id, COUNT(*) - 1 AS total_subordinates
    FROM emp_tree
    GROUP BY root_id
    HAVING COUNT(*) > 1
),
managers_with_subs AS (
    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID, msc.total_subordinates
    FROM Employees e
    JOIN manager_subordinates_count msc ON e.EmployeeID = msc.manager_id
    JOIN Roles r ON e.RoleID = r.RoleID
    WHERE r.RoleName = 'Менеджер'
),
employee_projects AS (
    SELECT mws.EmployeeID, STRING_AGG(DISTINCT p.ProjectName, ', ' ORDER BY p.ProjectName) AS project_names
    FROM managers_with_subs mws
    LEFT JOIN Tasks t ON mws.EmployeeID = t.AssignedTo
    LEFT JOIN Projects p ON t.ProjectID = p.ProjectID
    WHERE p.ProjectName IS NOT NULL
    GROUP BY mws.EmployeeID
),
employee_tasks AS (
    SELECT mws.EmployeeID, STRING_AGG(t.TaskName, ', ' ORDER BY t.TaskName) AS task_names
    FROM managers_with_subs mws
    LEFT JOIN Tasks t ON mws.EmployeeID = t.AssignedTo
    WHERE t.TaskName IS NOT NULL
    GROUP BY mws.EmployeeID
)
SELECT 
    mws.EmployeeID,
    mws.Name AS EmployeeName,
    mws.ManagerID,
    d.DepartmentName,
    r.RoleName,
    ep.project_names AS ProjectNames,
    et.task_names AS TaskNames,
    mws.total_subordinates AS TotalSubordinates
FROM managers_with_subs mws
JOIN Departments d ON mws.DepartmentID = d.DepartmentID
JOIN Roles r ON mws.RoleID = r.RoleID
LEFT JOIN employee_projects ep ON mws.EmployeeID = ep.EmployeeID
LEFT JOIN employee_tasks et ON mws.EmployeeID = et.EmployeeID
ORDER BY mws.Name;
