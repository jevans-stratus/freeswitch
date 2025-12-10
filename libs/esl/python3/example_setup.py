# Example setup.py for packaging the ESL library
from setuptools import setup
from setuptools.dist import Distribution

class BinaryDistribution(Distribution):
    """Distribution which always forces a binary package with platform name"""
    def has_ext_modules(self):
        return True

setup(
    name="freeswitch-esl",
    version="1.0.0",
    description="FreeSWITCH Event Socket Library for Python 3.12",
    py_modules=["ESL"],
    package_data={"": ["_ESL.so"]},
    include_package_data=True,
    distclass=BinaryDistribution,
    python_requires=">=3.12",
    classifiers=[
        "Development Status :: 5 - Production/Stable",
        "Intended Audience :: Developers",
        "License :: OSI Approved :: Mozilla Public License 1.1 (MPL 1.1)",
        "Programming Language :: Python :: 3.12",
        "Topic :: Communications :: Telephony",
        "Topic :: Software Development :: Libraries :: Python Modules",
    ],
)