<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/calculator.css">
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title> 全功能计算器 2(键盘)</title>
</head>
<body>
<div class="calculator">
    <div class="time">
        <p>当前时间: <span id="currentTime"></span></p>
    </div>
    <div id="display" class="display">0</div>
    <div class="buttons">
        <button class="reset" onclick="clearDisplay()">C</button>
        <button class="reset" onclick="deleteLast()">←</button>
        <button class="reset" onclick="appendOperator('%')">%</button>
        <button class="operator" onclick="appendOperator('/')">÷</button>

        <button onclick="appendNumber('7')">7</button>
        <button onclick="appendNumber('8')">8</button>
        <button onclick="appendNumber('9')">9</button>
        <button class="operator" onclick="appendOperator('*')">×</button>

        <button onclick="appendNumber('4')">4</button>
        <button onclick="appendNumber('5')">5</button>
        <button onclick="appendNumber('6')">6</button>
        <button class="operator" onclick="appendOperator('-')">-</button>

        <button onclick="appendNumber('1')">1</button>
        <button onclick="appendNumber('2')">2</button>
        <button onclick="appendNumber('3')">3</button>
        <button class="operator" onclick="appendOperator('+')">+</button>

        <button onclick="appendNumber('0')">0</button>
        <button onclick="appendNumber('.')">.</button>
        <button class="equal" onclick="calculateResult()">=</button>
    </div>
</div>

<script>
    const display = document.getElementById('display');
    let pending = false;  //防止重复提交

    function appendNumber(num) {
        if(display.innerText === '0' || display.innerText === 'Error') {
            display.innerText = num;
            return;
        }
        if (num === '.') {
            //防止在当前数字段重复小数点
            const tokens = display.innerText.split(/[\+\-\*\/%]/);
            const last = tokens[tokens.length - 1];
            if(last.includes('.')){
                return;
            }
        }
        display.innerText += num;
    }

    function appendOperator(op) {
        const lastChar = display.innerText.slice(-1);
        if("+-*/".includes(lastChar)) {
            display.innerText = display.innerText.slice(0, -1) + op;
        }else if(lastChar === '%' && op === '%'){
            return;
        }else{
            display.innerText += op;
        }
    }

    function clearDisplay(){
        display.innerText = '0';
    }

    function deleteLast() {
        if(display.innerText.length === 1 || display.innerText === 'Error') {
            display.innerText = '0';
        }else {
            display.innerText = display.innerText.slice(0, -1);
        }
    }

    //时间
    function updateTime() {
        const now = new Date();
        document.getElementById('currentTime').textContent = now.toLocaleString();
    }
    setInterval(updateTime, 1000);
    updateTime();

    function calculateResult() {
        if(pending){
            return;
        }
        pending = true;
        const expression = display.innerText;

        fetch('calculate', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({expression})
        })
            .then(async res => {
                pending = false;
                if(!res.ok){
                    //尝试读取错误信息
                    const err = await res.json().catch(()=>({error: 'Network error'}));
                    throw new Error(err.error || 'Server error');
                }
                return res.json();
            })
            .then(data => {
                if(data.ok) {
                    display.innerText = data.result;
                } else {
                    display.innerText = 'Error';
                    console.warn('calc error:', data.error);
                }
            })
            .catch(err => {
                pending = false;
                console.error(err);
                display.innerText = 'Error';
            });
    }

    //键盘支持
    document.addEventListener('keydown', e => {
        if(/\d/.test(e.key)) {
            appendNumber(e.key);
        }else if(e.key === '.') {
            appendNumber('.');
        }else if(['+','-','/','*','%'].includes(e.key)) {
            appendOperator(e.key);
        }else if(e.key === 'Enter') {
            calculateResult();
        }else if(e.key === 'Backspace') {
            deleteLast();
        }else if(e.key === 'Escape') {
            clearDisplay();
        }
    });

</script>
</body>
</html>