import dagger

@dagger.object_type
class Tf:
    \"\"\"Terraform helpers (Python impl)\"\"\"

    @dagger.function
    async def hello(self) -> str:
        return "hello from Python!"