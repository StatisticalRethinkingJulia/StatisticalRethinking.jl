"""
    notebook_layout(; max_width = "3500px", left = "max(10px, 3%)",
                    right = "max(10px, 8%)")

HTML that sets a Pluto notebook's page width and side padding: the
`<style>` cell at the top of every notebook. Use it as a cell's value:

```julia
notebook_layout(right = "max(200px, 38%)")
```
"""
function notebook_layout(; max_width = "3500px", left = "max(10px, 3%)",
        right = "max(10px, 8%)")
    HTML("""
    <style>
    	main {
    		margin: 0 auto;
    		max-width: $max_width;
    		padding-left: $left;
    		padding-right: $right;
    	}
    </style>
    """)
end
