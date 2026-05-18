set define off;
set serveroutput on;
DECLARE
     CURSOR dashboard_cursor IS
        SELECT distinct d.dashboard_name,d.title, d.description from dashboards d where 1=1
        and d.dashboard_name IN COALESCE(null, d.dashboard_name);
    CURSOR chart_cursor IS
        SELECT d.dashboard_name, a.chart_name, a.description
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
    <link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Ubuntu:ital,wght@0,300;0,400;0,500;0,700;1,300;1,400;1,500;1,700&display=swap" rel="stylesheet">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Open+Sans:ital,wght@0,300..800;1,300..800&family=Ubuntu:ital,wght@0,300;0,400;0,500;0,700;1,300;1,400;1,500;1,700&display=swap" rel="stylesheet">    
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.6.0/css/all.min.css" integrity="sha512-Kc323vGBEqzTmouAECnVceyQqyqdsSiqLQISBL29aUW4U/M7pSPA/gEUZQqv1cwx4OnYxTxve5UMg5GT6L4JJg==" crossorigin="anonymous" referrerpolicy="no-referrer" />

<script src="./html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.20/jspdf.plugin.autotable.min.js"></script>

</head>
<body id="body">
    <div id="top-header">
        <ul>
            <li><input id="input" type="text" placeholder="Add color code"></li>
            <li><button id="chng_color" class="color-btn">Change Color</button></li>
        </ul>
        <button class="color-btn" onclick="Convert_HTML_To_PDF();">Export to PDF</button>
    </div>
    
    <div id="main-container">
        <div id="sub-header">
            <img src="./logo.png" alt="">
        </div>
        <div id="content-container">
    ');

    -- Open cursor
    FOR dash_rec IN dashboard_cursor LOOP
        DBMS_OUTPUT.PUT_LINE('<div id="heading">
        <h1>'||dash_rec.dashboard_name||'</h1></div>');
        DBMS_OUTPUT.PUT_LINE(' <div id="description">
                <p id="dashboard-description"></p>       
            </div>
            <div id="tab">
                <h2>'||chart_rec.title||'
        <i class="fa-solid fa-chevron-right"></i></h2>
            </div>
            <div class="container">
                <table id="table" border="1" cellpadding = "5"
                    <thead>
                        <tr>
                            <th width = "30%">Chart Name</th>
                            <th>Description</th>
                        </tr>
                    </thead>
                    <tbody>');
            FOR chart_rec IN chart_cursor LOOP
                IF 
                    chart_rec.dashboard_name = dash_rec.dashboard_name THEN
                    DBMS_OUTPUT.PUT_LINE('<tr>
--            
                    <td>'||' '||chart_rec.chart_name ||' </td>
                    <td>'||chart_rec.description ||'</td>
                </tr>');
                END IF;        
            END LOOP;
            DBMS_OUTPUT.PUT_LINE('</tbody>
        </table>
    </div>');
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('</div>
    </div>
</body>
<script>
    const dashboardData = {
        description: `||dash_rec.description||`
    };

    const formattedDescription = dashboardData.description.replace(/\n/g, "<br>");
    document.getElementById("dashboard-description").innerHTML = formattedDescription;
</script>
</html>');

END;