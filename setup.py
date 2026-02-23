from setuptools import setup, find_packages

setup(
    name="celonis-migration",
    version="1.0.0",
    description="Celonis to Power BI Migration Tool",
    author="Rohan A",
    packages=find_packages(where="src"),
    package_dir={"": "src"},
    install_requires=[
        "pycelonis>=2.0.0",
        "pandas>=2.0.0",
        "pydantic>=2.0.0",
        "python-dotenv>=1.0.0",
        "requests>=2.31.0",
        "tqdm>=4.65.0",
    ],
    python_requires=">=3.9",
)