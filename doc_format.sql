set define off;
set serveroutput on;
DECLARE
html_output  CLOB;
css_output clob;
file_handle  UTL_FILE.FILE_TYPE;
     CURSOR dashboard_cursor IS
        SELECT distinct d.dashboard_name,d.title, d.description from dashboards d where 1=1
        and d.dashboard_name IN COALESCE(null, d.dashboard_name) 
        and d.description is not null fetch first 2 row only;
    CURSOR chart_cursor IS
        SELECT d.dashboard_name, a.chart_name, a.description
        FROM charts a
        JOIN dashboard_details dd ON dd.chart_id = a.chart_id
        JOIN dashboards d ON d.dashboard_id = dd.dashboard_id
        WHERE d.dashboard_name IN COALESCE(null, d.dashboard_name);

    dashboard_name_prev VARCHAR2(255) := '';
BEGIN
DBMS_OUTPUT.ENABLE(1000000000);
/*
-- creating a directory where the file will be saved
EXECUTE IMMEDIATE 'CREATE OR REPLACE DIRECTORY my_dir AS "/home/oracle/Documents/Sofiya"';
-- Grant necessary privileges to the user
EXECUTE IMMEDIATE 'GRANT READ, WRITE ON DIRECTORY my_dir TO XXSPLASH_885';
*/
css_output :='

* {
 box-sizing: border-box;
 padding: 0%;
 margin: 0%;
 /* font-family: Verdana, Geneva, Tahoma, sans-serif; */
}

#top-header{
    height: 50px;
    /* border: 2px solid; */
    display: flex;
    align-items: center;
    justify-content: space-around;
    background-color: #f6f8fa;
   
}
#top-header ul{
    display: flex;
    align-items: center;
    justify-content: center;
    margin-left: 100px;
    list-style-type: none;
}
#top-header ul li input{
    height: 30px;
    width: 150px;
    border: 1px solid #3498db;
    background-color: #f6f8fa;
    border-radius: 5px;
    padding-left: 30px;
   
}
#top-header ul li input::placeholder{
    color: #3498db;
    font-family: popins;
    font-size: 15px;
    
}
#top-header ul li input:focus {
    outline: none;
    font-family: popins;
}

.color-btn{
    height: 30px;
    width: 150px;
    background-color: #3498db;
    color: #f6f8fa;
    border: none;
    border-radius: 5px;
    margin-left: 10px;
}


/* ---------------------------------------------------------------- */
.sticky-padding {
    padding-top: 200px; /* Same as the height of the header */
}

#sub-header{
    height: 90px;
    width: 90%;
    margin: auto;
    border-bottom:1px solid #3498db;
    box-shadow: rgba(33, 35, 38, 0.1) 0px 10px 10px -10px;
    /* box-shadow: rgba(50, 50, 93, 0.25) 0px 13px 27px -5px, rgba(0, 0, 0, 0.3) 0px 8px 16px -8px; */
    display: flex;
    align-items: center;
    justify-content: left;
    background-color: #fff;
}





#heading{
    /* border: 2px solid; */
    height: 100px;
    width: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
    /* background-color: #f6f8fa; */
    
}
 h1,h2{
    /* font-size: 40px; */
    font-family: "Ubuntu", sans-serif;
  font-weight: 700;
  font-style: normal;
  color: #3b3b3b;

}
#description{
    /* border: 2px solid; */
    width: 90%;
    margin: auto;
    color: #3b3b3b;
    font-family:  "Open Sans", sans-serif;
}
#dashboard-description{
    color: #3b3b3b;
    font-family:  "Open Sans", sans-serif;
}

#tab{
    /* border: 2px solid; */
    height: 70px;
    display: flex;
    align-items: center;
    justify-content: flex-start;
    margin-left: 5%;
}

#table{
    
    width: 90%;
    margin: auto;
    border-radius: 5px;
    /* background-color: #ecf0f1; */
    border-color: #3b3b3b;
    
}

#table tbody tr:nth-child(even) {
    background-color: #f2f2f2; /* Light gray */
}

#table tbody tr:nth-child(odd) {
    background-color: #ffffff; /* White */
}

th{
    font-family: "Ubuntu", sans-serif;
  font-weight: 700;
  font-style: normal;
  color: #3b3b3b;
    padding: 10px;
    background-color: #a29bfe;
}
td{
    color: #3b3b3b;
    font-family:  "Open Sans", sans-serif;
    padding: 20px;
}
/* --------------------------------------sticky header---------------------------------------- */

.sticky {
    width: 90%;
    position: fixed;
    top: 0;
    left: 5%;
    z-index: 10000;
  }



 
';

--    -- Open the file for writing
--    file_handle := UTL_FILE.FOPEN('MY_DIR', 'style.css', 'w', 32767);
--
--    -- Write the css content to the file
--   UTL_FILE.PUT(file_handle, css_output);
--   
--   -- Close the file
--   UTL_FILE.FCLOSE(file_handle);
   
-- Initialize HTML content
html_output:='<!DOCTYPE html>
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
<body>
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
    ';
--    -- Open the file for writing
--    file_handle := UTL_FILE.FOPEN('MY_DIR', 'dashboard_report.html', 'w', 32767);
    -- Open cursor
    FOR dash_rec IN dashboard_cursor LOOP
        html_output:=(html_output||' <div id="heading">
        <h1>'||dash_rec.dashboard_name||'</h1></div>');
        html_output:=(html_output||'<div id="description">
                <p id="dashboard-description">'||dash_rec.description||'</p>       
            </div>
            <div id="tab">
                <h2>'||dash_rec.title||
--        html_output:=(html_output||' <p> '||COALESCE(dash_rec.description, 'This is dashboard description')||' </p>');
       '<i class="fa-solid fa-chevron-right"></i></h2>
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
                    html_output:=(html_output||'<tr>
                    <td>'||' '||chart_rec.chart_name ||' </td>
                    <td class="chrt_desc">'||chart_rec.description ||'</td>
                </tr>');
                END IF;        
            END LOOP;
            html_output:=(html_output||'</tbody>
        </table>
    </div>');
    END LOOP;
    html_output:=(html_output||'
     </div>
    </div>
</body>
<script src="./test12.js"></script>
<script>
    document.addEventListener("DOMContentLoaded", function() {
    function formatText(element) {
        element.innerHTML = element.innerHTML.replace(/\n/g, '<br>');
    }

    const descriptions = document.querySelectorAll('.dashboard-description');
    descriptions.forEach(formatText);

    const chartDescriptions = document.querySelectorAll('.chrt_desc');
    chartDescriptions.forEach(formatText);
});

</script>');


DBMS_OUTPUT.PUT_LINE(html_output);
 -- Write the HTML content to the file
--   UTL_FILE.PUT(file_handle, html_output);
--   
--   -- Close the file
--   UTL_FILE.FCLOSE(file_handle);
--EXCEPTION
--   WHEN OTHERS THEN
--      -- Handle exceptions and ensure the file is closed
--      IF UTL_FILE.IS_OPEN(file_handle) THEN
--         UTL_FILE.FCLOSE(file_handle);
--      END IF;
--      RAISE;
END;
/
--SELECT * FROM ALL_DIRECTORIES WHERE DIRECTORY_NAME = 'MY_DIR';S