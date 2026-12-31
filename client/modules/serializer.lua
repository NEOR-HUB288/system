local env = (getgenv and getgenv()) or _G

local function serialize(val, depth, seen)
    depth = depth or 0
    seen = seen or {}

    if depth > 4 then
        return "{...}"
    end

    local t = typeof(val)
    if t == "string" then
        return string.format("%q", val)
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(val)
    elseif t == "Instance" then
        return string.format("Instance(%s: %s)", val.ClassName, val:GetFullName())
    elseif t == "Vector3" then
        return string.format("Vector3(%.2f, %.2f, %.2f)", val.X, val.Y, val.Z)
    elseif t == "Vector2" then
        return string.format("Vector2(%.2f, %.2f)", val.X, val.Y)
    elseif t == "CFrame" then
        return string.format("CFrame(%.2f, %.2f, %.2f)", val.X, val.Y, val.Z)
    elseif t == "Color3" then
        return string.format("Color3(%.2f, %.2f, %.2f)", val.R, val.G, val.B)
    elseif t == "EnumItem" then
        return tostring(val)
    elseif t == "table" then
        if seen[val] then
            return "{<circular>}"
        end
        seen[val] = true

        local parts = {}
        local count = 0
        for k, v in pairs(val) do
            count += 1
            if count > 25 then
                table.insert(parts, "...(+itens)")
                break
            end
            local keyStr = (type(k) == "string" and string.match(k, "^[%a_][%w_]*$"))
                and k
                or ("[" .. serialize(k, depth + 1, seen) .. "]")
            table.insert(parts, keyStr .. " = " .. serialize(v, depth + 1, seen))
        end
        return "{ " .. table.concat(parts, ", ") .. " }"
    end

    return string.format("<%s: %s>", t, tostring(val))
end

env.MCPSerialize = serialize
return serialize