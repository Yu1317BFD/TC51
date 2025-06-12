print("< LinearFit > Load functions.LinearFit.lua....")
local _LinearFit = {}

local function Sum_Average(d, d_len)
    local z = 0;
    for i = 1, d_len do
        z = z + d[i];
    end
    z = z / d_len;
    return z;
end

local function X_Y_By(m, n, d_len)
    local z = 0;
    for i = 1, d_len do
        z = z + m[i] * n[i];
    end
    return z;
end

local function Squre_sum(c, d_len)
    local z = 0;
    for i = 1, d_len do
        z = z + c[i] * c[i];
    end
    return z;
end

----------------------------------Linear Fitting----------------------------------------------------
function _LinearFit.Linear_Fit(X, Y) -- Y=K*X+R
    local K = 0; -- 拟合直线的斜率
    local R = 0; -- 拟合直线的截距
    local d_len = 0
    if #X >= #Y then
        d_len = #Y
    elseif #X < #Y then
        d_len = #X
    end
    local x_sum_average = Sum_Average(X, d_len);
    local y_sum_average = Sum_Average(Y, d_len);
    local x_square_sum = Squre_sum(X, d_len);
    local x_multiply_y = X_Y_By(X, Y, d_len);
    K = (x_multiply_y - d_len * x_sum_average * y_sum_average) / (x_square_sum - d_len * x_sum_average * x_sum_average);
    R = y_sum_average - K * x_sum_average;
    return K, R
end

print("< LinearFit > Load functions.LinearFit.lua Success")
return _LinearFit;
