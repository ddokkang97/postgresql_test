<%@ page contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<script type="text/javascript" src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.dhtmlx.com/suite/edge/suite.js"></script>
<link rel="stylesheet" href="https://cdn.dhtmlx.com/suite/edge/suite.css">
<style>
    .row-css { background: #eef1f7 !important; }
</style>
</head>
<body>
<div id="processDIV">
    <div style="width: 100%; height: 100vh;" id="layout"></div>
</div>
<script type="text/javascript">
    var modelID = "900800";
    var gridChk = "element";
    var grid, layout; 

    $(document).ready(function() {
        $("#layout").css("height", (window.innerHeight - 20) + "px");
        window.onresize = function() { $("#layout").css("height", (window.innerHeight - 20) + "px"); };
        view(gridChk);
    });

    function view(e){
        gridChk = e;
        if (grid) grid.destructor();
        if (layout) layout.destructor();

        layout = new dhx.Layout("layout", { rows: [{ id: "a" }] });

        var columns = [
            { width: 350, id: "ItemName", type: "string", header: [{ text: "명칭", align:"center" }, { content: "inputFilter" }], htmlEnable: true },
            { id: "Path", type: "string", header: [{ text: "경로", align:"center" }, { content: "inputFilter" }]},
            { width: 90, id: "OwnerTeamName", type: "string", header: [{ text: "관리조직", align:"center" }, { content: "inputFilter" }], align: "center"},
            { width: 80, id: "AuthorName", type: "string", header: [{ text: "담당자", align:"center" }, { content: "inputFilter" }], align: "center"},
            { width: 90, id: "LastUpdated", type: "string", header: [{ text: "수정일", align:"center" }, { content: "inputFilter" }], align: "center"},
            { width: 80, id: "StatusName", type: "string", header: [{ text: "상태", align:"center" }, { content: "inputFilter" }], align: "center", htmlEnable: true,
                template: (v, row) => {
                    if(row.Status == "NEW1") return "<span style='color:blue;font-weight:bold'>"+v+"</span>";
                    if(row.Status == "MOD1") return "<span style='color:orange;font-weight:bold'>"+v+"</span>";
                    return v;
                }
            },
            { hidden: true, id: "ItemID", header: [{ text: "" }, { text: "" }]},
            { hidden: true, id: "ClassCode", header: [{ text: "" }, { text: "" }]},
            { hidden: true, id: "AuthorID", header: [{ text: "" }, { text: "" }]},
            { hidden: true, id: "Blocked", header: [{ text: "" }, { text: "" }]},
            { hidden: true, id: "ElementID", header: [{ text: "" }, { text: "" }]}
        ];

        grid = new dhx.Grid(null, {
            columns: columns,
            group: { order: "ItemName", panel: false },
            groupable: true, autoWidth: true, resizable: true, selection: "row", tooltip: false, height: "100%",
        });
        layout.getCell("a").attach(grid);
        fnReload();
    }

    var languageID = "1042";
    var s_itemID = "100659";
    var MTCategory = "TOBE";
    
    async function fnReload() {
        const requestData = {
            s_itemID: s_itemID,
            modelID: modelID,
            gridChk: gridChk,
            languageID: languageID,
            MTCategory: MTCategory
        };
        
        const params = $.param(requestData);
        const url = "test/getModelElmList_pg.do?" + params;
    
        try {
            const response = await fetch(url, { method: 'GET' });
            if (!response.ok) throw new Error("Server response error: " + response.status);
            const result = await response.json();
            if (result) fnReloadGrid(grid, result);
            else fnReloadGrid(grid, []);
        } catch (error) {
            console.error("fnReload error:", error);
            alert(error.message);
        }
    }
    
    function fnReloadGrid(targetGrid, newGridData){
        targetGrid.data.parse(newGridData);
        targetGrid.data.forEach(function(item) { if (item.parent === "1") targetGrid.addRowCss(item.id, "row-css"); });
    }
</script>
</body>
</html>
