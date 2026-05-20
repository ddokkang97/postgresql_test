<%@ page contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<script type="text/javascript" src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="assets/dhtmlx/suite.js"></script>
<link rel="stylesheet" href="assets/dhtmlx/suite.css">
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
    var grid; 

    $(document).ready(function() {
        $("#layout").css("height", (window.innerHeight - 20) + "px");
        window.onresize = function() { $("#layout").css("height", (window.innerHeight - 20) + "px"); };
        view(gridChk);
    });

    function view(e){
        gridChk = e;
        if (grid) grid.destructor();

        var columns = [
            { width: 350, id: "ItemName", type: "string", header: [{ text: "명칭", align:"center" }, { content: "inputFilter" }], htmlEnable: true,
                template: (value, row) => {
                    if (row.id === "1") {
                        return "<span style='font-weight:bold'>" + row.ItemName + "</span>";
                    }
                    if (row.icon) {
                        return "<span style='font-weight:bold'>" + row.ItemName + "</span>";
                    }
                    return row.ItemName;
                }
            },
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
            { hidden: true, id: "ElementID", header: [{ text: "" }, { text: "" }]},
            { hidden: true, id: "GroupName", header: [{ text: "" }, { text: "" }]}
        ];

        grid = new dhx.Grid("layout", {
            columns: columns,
            group: { panel: false },
            autoWidth: true,
            resizable: true,
            selection: "row",
            tooltip: false,
            height: "100%"
        });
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
        var sourceData = (newGridData || []).slice();
        var classNameById = {};

        sourceData.forEach(function(item) {
            if (item.parent === "1") {
                classNameById[item.id] = item.ItemName;
            }
        });

        var normalizedData = sourceData
            .filter(function(item) {
                return item.id !== "1" && item.parent !== "1";
            })
            .map(function(item) {
                var normalizedItem = Object.assign({}, item);
                normalizedItem.GroupName = classNameById[item.parent] || item.ClassName || item.classname || "기타";
                return normalizedItem;
            });

        if (targetGrid.data.isGrouped()) {
            targetGrid.data.ungroup();
        }
        targetGrid.data.parse(normalizedData);
        targetGrid.data.group(["GroupName"]);
    }
</script>
</body>
</html>
