set define off;
set serveroutput on;
DECLARE
     CURSOR dashboard_cursor IS
        SELECT distinct d.dashboard_name, d.description from dashboards d where 1=1
        and d.dashboard_name IN COALESCE(null, d.dashboard_name);
    CURSOR chart_cursor IS
        SELECT d.dashboard_name,d.title, a.chart_name, a.description
        FROM charts a
        JOIN dashboard_details dd ON dd.chart_id = a.chart_id
        JOIN dashboards d ON d.dashboard_id = dd.dashboard_id
        WHERE d.dashboard_name IN COALESCE(null, d.dashboard_name);

    dashboard_name_prev VARCHAR2(255) := '';
BEGIN
    -- Initialize HTML content
DBMS_OUTPUT.PUT_LINE('<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    ');

    -- Open cursor
    FOR dash_rec IN dashboard_cursor LOOP
        DBMS_OUTPUT.PUT_LINE('<div id="heading">
        <h1>'||dash_rec.dashboard_name||'</h1></div>');
        DBMS_OUTPUT.PUT_LINE('<p> '||dash_rec.description||' </p>
        <div class="container">
        <table id="table" border="1" cellpadding = "5"
            <thead>
                <tr>
                    <th>Dashboard Name</th>
                    <th>Tab Name</th>
                    <th>Chart Name</th>
                    <th>Description</th>
                </tr>
            </thead>
            <tbody>');
            FOR chart_rec IN chart_cursor LOOP
                IF 
                    chart_rec.dashboard_name = dash_rec.dashboard_name THEN
                    DBMS_OUTPUT.PUT_LINE('<tr>
                    <td> '||chart_rec.dashboard_name ||'</td>
                    <td>'||chart_rec.title||'</td>
                    <td>'||' '||chart_rec.chart_name ||' </td>
                    <td>'||chart_rec.description ||'</td>
                </tr>');
                END IF;        
            END LOOP;
            DBMS_OUTPUT.PUT_LINE('</tbody>
        </table>
    </div>');
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('
    </body>
</html>');
END;