for _, win in ipairs(vim.api.nvim_list_wins()) do
    vim.notify(tostring(win))
end

