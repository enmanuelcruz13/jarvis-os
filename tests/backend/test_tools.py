import pytest
from app.modules.tools.registry import Tool, ToolRegistry


def test_tool_registry():
    registry = ToolRegistry()

    async def dummy_func(query: str) -> str:
        return f"Result: {query}"

    tool = Tool(
        name="test_tool",
        description="A test tool",
        parameters={
            "type": "object",
            "properties": {"query": {"type": "string"}},
        },
        function=dummy_func,
    )

    registry.register(tool)

    assert registry.get("test_tool") is not None
    assert registry.get("nonexistent") is None

    tools_list = registry.list_tools()
    assert len(tools_list) == 1
    assert tools_list[0]["function"]["name"] == "test_tool"


@pytest.mark.asyncio
async def test_tool_execution():
    registry = ToolRegistry()

    async def add_numbers(a: int, b: int) -> str:
        return str(a + b)

    tool = Tool(
        name="add",
        description="Add numbers",
        parameters={},
        function=add_numbers,
    )

    registry.register(tool)
    result = await registry.execute("add", {"a": 2, "b": 3})
    assert result == "5"


@pytest.mark.asyncio
async def test_tool_not_found():
    registry = ToolRegistry()
    result = await registry.execute("nonexistent", {})
    assert "no encontrada" in result
