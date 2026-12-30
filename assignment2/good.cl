var total = 3 + 4 * 2;
if total > 10 then
  print("big");
else
  total = total * 2;
  print(total);
fi
{
  var t = (total - 1) / 2;
  print(t);
}
// all operators and literals
var x;
x = 1 + 2 * 3;
x = x - 1 - 2;
x = (x - 1) * 3 % 4 / 2;
var f = 3.14;
var b = true;
b = false;
b = x < 1;
b = x <= 1;
b = x > 1;
b = x >= 1;
b = x == 1;
b = x != 1;
/* empty bodies and nesting */
if x then fi
if x then else fi
{ }
{ { print(x); } }
IF x THEN
  IF b THEN PRINT("in"); FI
FI
