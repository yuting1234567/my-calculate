package com.yuting.calculator.calculate2;

import net.objecthunter.exp4j.Expression;
import net.objecthunter.exp4j.ExpressionBuilder;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.Map;
import java.util.regex.Pattern;

@RestController
public class Calculate3Controller {

    private static final Logger logger = LoggerFactory.getLogger(Calculate3Controller.class);

    private static final Pattern ALLOWED = Pattern.compile("^[0-9()+\\-*/.\\s%]+$");

    @PostMapping(value="/calculate",
                 consumes = MediaType.APPLICATION_JSON_VALUE,
                 produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<Map<String, Object>> calculate(@RequestBody Map<String, String> body) {
        String expression = body.get("expression");
        if(expression == null || expression.trim().isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("ok", false, "error", "empty expression"));
        }

        expression = expression.trim()
                .replace("×", "*")
                .replace("÷", "/");

        if(!ALLOWED.matcher(expression).matches()) {
            return ResponseEntity.badRequest().body(Map.of("ok", false, "error", "invalid characters"));
        }

        //简单处理百分号：把"50%" => "(50/100)"
        expression = expression.replaceAll("([0-9\\.]+)%", "($1/100)");

        try{
            Expression exp = new ExpressionBuilder(expression).build();
            double result = exp.evaluate();

            //排除NaN/Infinity(如除零)
            if(Double.isInfinite(result) || Double.isNaN(result)) {
                return ResponseEntity.unprocessableEntity()
                        .body(Map.of("ok", false, "error", "invalid math result"));
            }

            //控制精度与输出格式(最多为 15 位有效数字，去掉无意义的 0)
            BigDecimal bd = new BigDecimal(result, new MathContext(15, RoundingMode.HALF_UP));
            String resultStr = bd.stripTrailingZeros().toPlainString();

            return ResponseEntity.ok(Map.of("ok", true, "result", resultStr));
        }catch(Exception e) {
            logger.warn("Failed to evaluate expression[{}]", expression, e);
            return ResponseEntity.status(HttpStatus.UNPROCESSABLE_ENTITY)
                    .body(Map.of("ok", false, "error", "evaluation error"));
        }
    }

}
