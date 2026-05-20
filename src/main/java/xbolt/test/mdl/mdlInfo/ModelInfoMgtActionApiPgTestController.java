package xbolt.test.mdl.mdlInfo;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.json.JSONArray;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import xbolt.cmm.controller.XboltController;
import xbolt.cmm.framework.util.StringUtil;
import xbolt.cmm.service.CommonService;
import xbolt.mdl.mdItm.dto.item.ModelElmDTO;

@Controller
@SuppressWarnings("unchecked")
public class ModelInfoMgtActionApiPgTestController extends XboltController {

    @Resource(name = "commonService")
    private CommonService commonService;

    @RequestMapping(value = "/test/getModelElmList_pg.do", produces = "application/json; charset=utf8")
    @ResponseBody
    public void getModelElmListPg(@ModelAttribute ModelElmDTO modelElmDTO,
            @RequestParam Map<String, String> requestParams,
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        List<Map<String, Object>> resultData = new ArrayList<>();
        Map<String, Object> modelMap = new HashMap<>();
        List<Map<String, Object>> prcList = new ArrayList<>();
        HashMap<String, Object> cmmMap = new HashMap<>();
        cmmMap.putAll(requestParams);

        try {
            String s_itemID = StringUtil.checkNull(modelElmDTO.getS_itemID(), "");
            String modelID = StringUtil.checkNull(modelElmDTO.getModelID(), "");
            String languageID = StringUtil.checkNull(cmmMap.get("sessionCurrLangType"),
                    StringUtil.checkNull(modelElmDTO.getLanguageID(), "1042"));
            String gridChk = StringUtil.checkNull(modelElmDTO.getGridChk(), "element");
            String MTCategory = StringUtil.checkNull(modelElmDTO.getMTCategory(), "");

            cmmMap.put("ItemID", s_itemID);
            cmmMap.put("languageID", languageID);
            cmmMap.put("ModelID", modelID);
            cmmMap.put("MTCategory", MTCategory);

            if ("connection".equals(gridChk)) {
                resultData = commonService.selectList("pg_model_SQL.getElementCxnItemList_gridList", cmmMap);
            } else {
                modelMap = commonService.select("pg_model_SQL.getModelViewer", cmmMap);
                if (modelMap == null || modelMap.isEmpty()) {
                    response.setContentType("application/json; charset=UTF-8");
                    response.getWriter().print("[]");
                    return;
                }

                cmmMap.put("modelID", modelMap.get("ModelID"));
                cmmMap.put("gridChk", gridChk);
                cmmMap.put("cxnYN", "N");

                if ("element".equals(gridChk)) {
                    cmmMap.put("classCode", StringUtil.checkNull(modelElmDTO.getClassCode(), ""));
                    cmmMap.put("searchKey", StringUtil.checkNull(modelElmDTO.getSearchKey(), ""));
                    cmmMap.put("searchValue", StringUtil.checkNull(modelElmDTO.getSearchValue(), ""));

                    List<Map<String, Object>> classCodes = commonService
                            .selectList("pg_common_SQL.getElementClassCode_commonSelect", cmmMap);
                    prcList = commonService.selectList("pg_model_SQL.getElementItemList_gridList", cmmMap);

                    List<Map<String, Object>> classCodeList = classCodes.stream().map(item -> {
                        Map<String, Object> newMap = new HashMap<>(item);
                        newMap.put("id", newMap.get("CODE"));
                        newMap.put("ItemName", newMap.get("NAME"));
                        newMap.put("parent", "1");
                        newMap.remove("CODE");
                        newMap.remove("NAME");
                        return newMap;
                    }).collect(Collectors.toList());

                    for (Map<String, Object> prcItem : prcList) {
                        Map<String, Object> newMap = new HashMap<>(prcItem);
                        newMap.put("ItemName", newMap.get("Identifier") + " " + newMap.get("ItemName"));
                        classCodeList.add(newMap);
                    }

                    modelMap.put("id", "1");
                    modelMap.put("ItemName", modelMap.get("ModelName") + "(" + modelMap.get("MCName") + ")");
                    modelMap.remove("LastUpdated");
                    classCodeList.add(modelMap);
                    resultData = classCodeList;
                } else if ("group".equals(gridChk)) {
                    cmmMap.put("groupClassCode", StringUtil.checkNull(modelElmDTO.getGroupClassCode(), ""));
                    cmmMap.put("groupElementCode", StringUtil.checkNull(modelElmDTO.getGroupElementCode(), ""));

                    prcList = commonService.selectList("pg_model_SQL.getGroupElementItemList_gridList", cmmMap);

                    prcList = prcList.stream().map(item -> {
                        Map<String, Object> newMap = new HashMap<>(item);
                        newMap.put("parent", item.get("GroupItemID"));
                        newMap.put("ItemName", item.get("ChildID") + " " + item.get("ChildItemName"));
                        return newMap;
                    }).collect(Collectors.toList());

                    List<Map<String, Object>> classCodes = commonService
                            .selectList("pg_common_SQL.getGroupElementClassCode_commonSelect", cmmMap);
                    List<Map<String, Object>> elementList = new ArrayList<>();

                    for (Map<String, Object> classInfo : classCodes) {
                        cmmMap.put("classCode", classInfo.get("CODE"));
                        List<Map<String, Object>> elementGroup = commonService
                                .selectList("pg_common_SQL.getGroupElementCode_commonSelect", cmmMap);

                        elementGroup.stream().map(item -> {
                            Map<String, Object> newMap = new HashMap<>(item);
                            newMap.put("id", item.get("ItemID"));
                            newMap.put("ItemName", classInfo.get("NAME") + " - " + item.get("NAME"));
                            newMap.put("parent", "1");
                            return newMap;
                        }).forEach(elementList::add);
                    }

                    modelMap.put("id", "1");
                    modelMap.put("ItemName", modelMap.get("ModelName") + "(" + modelMap.get("MCName") + ")");
                    modelMap.remove("LastUpdated");
                    elementList.add(modelMap);
                    elementList.addAll(prcList);
                    resultData = elementList;
                }
            }
        } catch (Exception e) {
            System.out.println(e);
            throw e;
        }

        JSONArray jsonArray = new JSONArray(resultData);
        response.setContentType("application/json; charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().print(jsonArray.toString());
    }
}
