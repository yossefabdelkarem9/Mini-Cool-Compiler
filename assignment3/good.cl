// every statement and operator
var total = 3 + 4 * 2;
var i;
var j;
var empty;
print(total);
print(empty);
print(7 / 2);
print(7 % 2);
print("a" + "b");
print(-2 * 3);
print(1 + 2 * 3);
print(10 - 4 - 3);
print((10 - 4) * 3);
print(1 < 2);
print(2 <= 1);
print(3 > 2);
print(3 >= 4);
print(5 == 5);
print(5 != 5);
print(true);
print(false);
print(3.5);
if total > 10 then
  print("big");
else
  print(-total);
fi
if 0 then print("no"); fi
if 1 then fi
{ }
{ total = total + 1; print(total); }
// multiplication table: a for inside a for
for i = 1; i <= 3; i = i + 1 loop
  for j = 1; j <= 3; j = j + 1 loop
    print(i * j);
    if j == i then print("diagonal"); fi
  pool
pool
// condition false from the start, and an empty body
for i = 9; i < 3; i = i + 1 loop print("never"); pool
for i = 0; i < 3; i = i + 1 loop pool
print(i);
