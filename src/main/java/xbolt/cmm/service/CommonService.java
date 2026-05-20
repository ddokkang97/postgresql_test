package xbolt.cmm.service;

import java.util.List;
import java.util.Map;

import javax.annotation.Resource;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Service;

@Service("commonService")
public class CommonService {

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public Map<String, Object> select(String statement, Object parameter) {
        return sqlSessionTemplate.selectOne(statement, parameter);
    }

    public List<Map<String, Object>> selectList(String statement, Object parameter) {
        return sqlSessionTemplate.selectList(statement, parameter);
    }
}
