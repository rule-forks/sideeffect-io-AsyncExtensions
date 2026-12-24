extension SharedUpstream {
    enum State {
        case available(Iterator)

        case busy
    }
}
