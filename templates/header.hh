#pragma once  // N.B. See https://en.wikipedia.org/wiki/Pragma_once

#include <string>

// Brief description of what this header provides.

namespace example {

class Example {
public:
    explicit Example(std::string name);

    const std::string& name() const;

private:
    std::string name_;
};

}  // namespace example
