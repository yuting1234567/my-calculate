package com.yuting.calculator.calculate2;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PageController {

    //如果有人请求获取的是“/”根目录，就交给下面这个home方法处理
    @GetMapping("/")
    public String home() {
        return "index";     // 会去 /WEB-INF/jsp/index.jsp 找文件
    }
}

