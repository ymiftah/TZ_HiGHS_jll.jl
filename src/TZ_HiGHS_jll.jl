# Use baremodule to shave off a few KB from the serialized `.ji` file
baremodule TZ_HiGHS_jll
using Base
using Base: UUID
import JLLWrappers

JLLWrappers.@generate_main_file_header("TZ_HiGHS")
JLLWrappers.@generate_main_file("TZ_HiGHS", UUID("1a46f0e3-e3e9-5b5d-a29f-726b80c4a04e"))
end  # module TZ_HiGHS_jll
