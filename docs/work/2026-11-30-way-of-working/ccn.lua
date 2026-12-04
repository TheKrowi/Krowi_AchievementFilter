-- Rough cyclomatic complexity per function for Lua 5.1 files.
-- CC = 1 + if + elseif + for + while + repeat + and + or (per function body, nested functions counted separately).
-- Usage: lua ccn.lua <file> ... ; prints "cc<TAB>lines<TAB>file:line<TAB>name"
local function lex(src)
    local toks, i, n, line = {}, 1, #src, 1
    while i <= n do
        local c = src:sub(i, i)
        if c == "\n" then line = line + 1; i = i + 1
        elseif c:match("%s") then i = i + 1
        elseif src:sub(i, i + 1) == "--" then
            local lvl = src:match("^%-%-%[(=*)%[", i)
            if lvl then
                local close = "]" .. lvl .. "]"
                local e = src:find(close, i, true) or n
                for _ in src:sub(i, e):gmatch("\n") do line = line + 1 end
                i = e + #close
            else
                local e = src:find("\n", i, true) or n + 1
                i = e
            end
        elseif c == "[" and src:match("^%[=*%[", i) then
            local lvl = src:match("^%[(=*)%[", i)
            local close = "]" .. lvl .. "]"
            local e = src:find(close, i, true) or n
            for _ in src:sub(i, e):gmatch("\n") do line = line + 1 end
            toks[#toks + 1] = { t = "str", line = line }
            i = e + #close
        elseif c == '"' or c == "'" then
            local j = i + 1
            while j <= n do
                local d = src:sub(j, j)
                if d == "\\" then j = j + 2
                elseif d == c or d == "\n" then break
                else j = j + 1 end
            end
            toks[#toks + 1] = { t = "str", line = line }
            i = j + 1
        elseif c:match("[%a_]") then
            local w = src:match("^[%w_]+", i)
            toks[#toks + 1] = { t = "id", v = w, line = line }
            i = i + #w
        else
            -- capture names like a.b:c for function names
            toks[#toks + 1] = { t = "op", v = c, line = line }
            i = i + 1
        end
    end
    return toks
end

local branch = { ["if"] = 1, ["elseif"] = 1, ["for"] = 1, ["while"] = 1, ["repeat"] = 1, ["and"] = 1, ["or"] = 1 }
local opens = { ["function"] = true, ["if"] = true, ["do"] = true, ["repeat"] = true }

for _, path in ipairs({ ... }) do
    local f = io.open(path, "rb")
    if f then
        local src = f:read("*a"); f:close()
        local toks = lex(src)
        local stack = {} -- each: {kind, fn}
        local fns = {}
        local cur -- current function record
        local i = 1
        while i <= #toks do
            local tk = toks[i]
            if tk.t == "id" then
                local v = tk.v
                if v == "function" then
                    -- name: following id(.id|:id)* before "("
                    local name, j = "", i + 1
                    while toks[j] and (toks[j].t == "id" or (toks[j].t == "op" and (toks[j].v == "." or toks[j].v == ":"))) do
                        name = name .. (toks[j].v); j = j + 1
                    end
                    if name == "" then
                        -- anonymous: look back for "x =" or "local x ="
                        local p = toks[i - 1]
                        if p and p.t == "op" and p.v == "=" and toks[i - 2] and toks[i - 2].t == "id" then name = toks[i - 2].v
                        else name = "<anon>" end
                    end
                    local rec = { name = name, line = tk.line, cc = 1, parent = cur }
                    fns[#fns + 1] = rec
                    stack[#stack + 1] = { kind = "function", prev = cur }
                    cur = rec
                elseif v == "if" then stack[#stack + 1] = { kind = "if" }; if cur then cur.cc = cur.cc + 1 end
                elseif v == "do" then
                    -- "do" after for/while belongs to that loop's block (already pushed)
                    local top = stack[#stack]
                    if top and top.pendingDo then top.pendingDo = nil else stack[#stack + 1] = { kind = "do" } end
                elseif v == "for" or v == "while" then
                    stack[#stack + 1] = { kind = v, pendingDo = true }; if cur then cur.cc = cur.cc + 1 end
                elseif v == "repeat" then stack[#stack + 1] = { kind = "repeat" }; if cur then cur.cc = cur.cc + 1 end
                elseif v == "until" then table.remove(stack)
                elseif v == "end" then
                    local top = table.remove(stack)
                    if top and top.kind == "function" then cur.endLine = tk.line; cur = top.prev end
                elseif branch[v] and cur then cur.cc = cur.cc + 1
                end
            end
            i = i + 1
        end
        for _, r in ipairs(fns) do
            print(("%d\t%d\t%s:%d\t%s"):format(r.cc, (r.endLine or r.line) - r.line + 1, path, r.line, r.name))
        end
    end
end
