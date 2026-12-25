import AsyncExtensions

Same(
    make: Script.init,
    show: \.text,
    operations: [
        ("channel", { Channels.plain($0) }),
        ("throwing channel", { Channels.throwing($0) }),
        ("passthrough subject", { Subjects.passthrough($0) }),
        ("current value subject", { Subjects.current($0) }),
        ("replay subject", { Subjects.replay($0) }),
        ("throwing passthrough subject", { Subjects.throwingPassthrough($0) }),
        ("throwing current value subject", { Subjects.throwingCurrent($0) }),
        ("throwing replay subject", { Subjects.throwingReplay($0) }),
        ("merge", { Combiners.merged($0) }),
        ("zip", { Combiners.zipped($0) }),
    ]
).run()
